<?php
declare(strict_types=1);
session_start(['cookie_httponly' => true, 'cookie_samesite' => 'Strict']);
require __DIR__ . '/db.php';

if (empty($_SESSION['csrf'])) {
    $_SESSION['csrf'] = bin2hex(random_bytes(32));
}
function e(?string $s): string { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); }

$flash = $_SESSION['flash'] ?? null;
unset($_SESSION['flash']);

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!hash_equals($_SESSION['csrf'], (string)($_POST['csrf'] ?? ''))) {
        http_response_code(403);
        exit('Invalid CSRF token');
    }
    $action = $_POST['action'] ?? '';
    $id     = filter_input(INPUT_POST, 'id', FILTER_VALIDATE_INT);
    $result = ['danger', 'Invalid request.'];

    try {
        if ($action === 'checkout' && $id) {
            $who = trim((string)($_POST['who'] ?? ''));
            if ($who === '' || mb_strlen($who) > 100) {
                $result = ['danger', 'Enter a name (max 100 characters).'];
            } else {
                $st = db()->prepare(
                    "UPDATE equipment SET status='checked_out', checked_out_by=?, checked_out_at=NOW()
                     WHERE id=? AND status='available'"
                );
                $st->execute([$who, $id]);
                $result = $st->rowCount() ? ['success', 'Item checked out to ' . $who . '.']
                                          : ['warning', 'Item is not available.'];
            }
        } elseif ($action === 'return' && $id) {
            $st = db()->prepare(
                "UPDATE equipment SET status='available', checked_out_by=NULL, checked_out_at=NULL
                 WHERE id=? AND status='checked_out'"
            );
            $st->execute([$id]);
            $result = $st->rowCount() ? ['success', 'Item returned.']
                                      : ['warning', 'Item was not checked out.'];
        } elseif ($action === 'add') {
            $name = trim((string)($_POST['name'] ?? ''));
            $cat  = trim((string)($_POST['category'] ?? ''));
            $tag  = strtoupper(trim((string)($_POST['asset_tag'] ?? '')));
            if ($name === '' || $cat === '' || !preg_match('/^[A-Z0-9-]{3,20}$/', $tag)) {
                $result = ['danger', 'All fields required. Asset tag: 3-20 chars, A-Z 0-9 -'];
            } else {
                $st = db()->prepare("INSERT INTO equipment (name, category, asset_tag) VALUES (?, ?, ?)");
                $st->execute([mb_substr($name, 0, 100), mb_substr($cat, 0, 50), $tag]);
                $result = ['success', 'Added ' . $name . '.'];
            }
        }
    } catch (PDOException $ex) {
        error_log('labapp: ' . $ex->getMessage());
        $result = $ex->getCode() === '23000'
            ? ['warning', 'That asset tag already exists.']
            : ['danger', 'Database error. Check the Apache error log.'];
    }

    $_SESSION['flash'] = $result;
    header('Location: /');
    exit;
}

$items = db()->query("SELECT * FROM equipment ORDER BY category, name")->fetchAll();
$out   = count(array_filter($items, fn($i) => $i['status'] === 'checked_out'));
$csrf  = e($_SESSION['csrf']);
?>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Lab Equipment Checkout</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<nav class="navbar navbar-dark bg-dark mb-4">
  <div class="container">
    <span class="navbar-brand">Lab Equipment Checkout</span>
    <span class="text-light small"><?= count($items) ?> items &middot; <?= $out ?> checked out</span>
  </div>
</nav>

<main class="container">
  <?php if ($flash): ?>
    <div class="alert alert-<?= e($flash[0]) ?> alert-dismissible fade show">
      <?= e($flash[1]) ?>
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  <?php endif; ?>

  <div class="card shadow-sm mb-4">
    <div class="card-header fw-semibold">Add equipment</div>
    <div class="card-body">
      <form method="post" class="row g-2">
        <input type="hidden" name="csrf" value="<?= $csrf ?>">
        <input type="hidden" name="action" value="add">
        <div class="col-md-4"><input name="name" class="form-control" placeholder="Name" maxlength="100" required></div>
        <div class="col-md-3"><input name="category" class="form-control" placeholder="Category" maxlength="50" required></div>
        <div class="col-md-3"><input name="asset_tag" class="form-control" placeholder="ASU-XX-000" maxlength="20" required></div>
        <div class="col-md-2 d-grid"><button class="btn btn-primary">Add</button></div>
      </form>
    </div>
  </div>

  <div class="card shadow-sm">
    <div class="table-responsive">
      <table class="table table-hover align-middle mb-0">
        <thead class="table-light">
          <tr><th>Asset tag</th><th>Name</th><th>Category</th><th>Status</th><th>Holder</th><th class="text-end">Action</th></tr>
        </thead>
        <tbody>
        <?php foreach ($items as $i): ?>
          <tr>
            <td><code><?= e($i['asset_tag']) ?></code></td>
            <td><?= e($i['name']) ?></td>
            <td><?= e($i['category']) ?></td>
            <td>
              <?php if ($i['status'] === 'available'): ?>
                <span class="badge text-bg-success">Available</span>
              <?php else: ?>
                <span class="badge text-bg-warning">Checked out</span>
              <?php endif; ?>
            </td>
            <td class="small">
              <?= e($i['checked_out_by']) ?>
              <?php if ($i['checked_out_at']): ?><br><span class="text-muted"><?= e($i['checked_out_at']) ?></span><?php endif; ?>
            </td>
            <td class="text-end">
              <form method="post" class="d-inline-flex gap-1">
                <input type="hidden" name="csrf" value="<?= $csrf ?>">
                <input type="hidden" name="id" value="<?= (int)$i['id'] ?>">
                <?php if ($i['status'] === 'available'): ?>
                  <input type="hidden" name="action" value="checkout">
                  <input name="who" class="form-control form-control-sm" placeholder="Your name" maxlength="100" required>
                  <button class="btn btn-sm btn-outline-primary">Check out</button>
                <?php else: ?>
                  <input type="hidden" name="action" value="return">
                  <button class="btn btn-sm btn-outline-success">Return</button>
                <?php endif; ?>
              </form>
            </td>
          </tr>
        <?php endforeach; ?>
        </tbody>
      </table>
    </div>
  </div>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
