import express from 'express';
import { MongoClient, ObjectId } from 'mongodb';

const { MONGO_USER, MONGO_PASS, PORT = 3000 } = process.env;
if (!MONGO_USER || !MONGO_PASS) {
  console.error('Missing MONGO_USER / MONGO_PASS (run with --env-file=.env)');
  process.exit(1);
}

const uri = `mongodb://${encodeURIComponent(MONGO_USER)}:${encodeURIComponent(MONGO_PASS)}@127.0.0.1:27017/?authSource=admin`;
const client = new MongoClient(uri);
await client.connect();
const col = client.db('labdb').collection('equipment');
await col.createIndex({ assetTag: 1 }, { unique: true });

const app = express();
app.disable('x-powered-by');
app.use(express.json({ limit: '10kb' }));

const STATUSES = ['available', 'checked_out'];
const FIELDS = [['name', 100], ['category', 50], ['assetTag', 20]];

function validate(body = {}, partial = false) {
  const data = {}, errors = [];
  for (const [key, max] of FIELDS) {
    const v = body[key];
    if (v === undefined) { if (!partial) errors.push(`${key} is required`); continue; }
    if (typeof v !== 'string' || !v.trim() || v.length > max) errors.push(`${key} must be a 1-${max} char string`);
    else data[key] = key === 'assetTag' ? v.trim().toUpperCase() : v.trim();
  }
  if (body.status !== undefined) {
    if (!STATUSES.includes(body.status)) errors.push(`status must be one of ${STATUSES.join(', ')}`);
    else data.status = body.status;
  }
  if (body.checkedOutBy !== undefined) {
    if (body.checkedOutBy !== null && (typeof body.checkedOutBy !== 'string' || body.checkedOutBy.length > 100))
      errors.push('checkedOutBy must be a string (max 100) or null');
    else data.checkedOutBy = body.checkedOutBy;
  }
  if (partial && !Object.keys(data).length && !errors.length) errors.push('no valid fields to update');
  return { data, errors };
}

const toId = (id) => (ObjectId.isValid(id) ? new ObjectId(id) : null);

app.get('/api/health', (req, res) => res.json({ status: 'ok', time: new Date().toISOString() }));

app.get('/api/equipment', async (req, res) => {
  const filter = STATUSES.includes(req.query.status) ? { status: req.query.status } : {};
  res.json(await col.find(filter).sort({ category: 1, name: 1 }).toArray());
});

app.get('/api/equipment/:id', async (req, res) => {
  const _id = toId(req.params.id);
  if (!_id) return res.status(400).json({ error: 'invalid id' });
  const item = await col.findOne({ _id });
  item ? res.json(item) : res.status(404).json({ error: 'not found' });
});

app.post('/api/equipment', async (req, res) => {
  const { data, errors } = validate(req.body);
  if (errors.length) return res.status(400).json({ errors });
  const doc = { status: 'available', checkedOutBy: null, ...data, createdAt: new Date() };
  const r = await col.insertOne(doc);
  res.status(201).json({ _id: r.insertedId, ...doc });
});

app.put('/api/equipment/:id', async (req, res) => {
  const _id = toId(req.params.id);
  if (!_id) return res.status(400).json({ error: 'invalid id' });
  const { data, errors } = validate(req.body, true);
  if (errors.length) return res.status(400).json({ errors });
  const updated = await col.findOneAndUpdate(
    { _id }, { $set: { ...data, updatedAt: new Date() } }, { returnDocument: 'after' }
  );
  updated ? res.json(updated) : res.status(404).json({ error: 'not found' });
});

app.delete('/api/equipment/:id', async (req, res) => {
  const _id = toId(req.params.id);
  if (!_id) return res.status(400).json({ error: 'invalid id' });
  const r = await col.deleteOne({ _id });
  r.deletedCount ? res.status(204).end() : res.status(404).json({ error: 'not found' });
});

app.use((req, res) => res.status(404).json({ error: 'route not found' }));
app.use((err, req, res, next) => {
  if (err.code === 11000) return res.status(409).json({ error: 'assetTag already exists' });
  if (err.type === 'entity.parse.failed') return res.status(400).json({ error: 'invalid JSON' });
  console.error(err);
  res.status(500).json({ error: 'internal error' });
});

app.listen(PORT, '127.0.0.1', () => console.log(`Equipment API on http://127.0.0.1:${PORT}`));
