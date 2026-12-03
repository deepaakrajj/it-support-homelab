<?php
// Copy to /etc/labapp/config.php (outside web root), then:
//   sudo chown root:www-data /etc/labapp/config.php && sudo chmod 640 /etc/labapp/config.php
return [
    'host' => 'localhost',
    'db'   => 'labdb',
    'user' => 'labuser',
    'pass' => 'CHANGE_ME',
];
