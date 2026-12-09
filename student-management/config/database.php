<?php
// Database configuration
$host = "https://vercel.com/faizan-ahmad1/student_management/GgZYMXoEwLLdTZ9rybczwcxZTa8E";
$username = "root";
$password = "";
$database = "student_management";

$conn = new mysqli($host, $username, $password, $database);

if ($conn->connect_error) {
    die("Database connection failed: " . $conn->connect_error);
}

$conn->set_charset("utf8mb4");

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

function h($value) {
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}

function require_login() {
    if (!isset($_SESSION['user_id'])) {
        header("Location: login.php");
        exit;
    }
}

function page_header($title) {
    $current = basename($_SERVER['PHP_SELF']);
    ?>
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title><?= h($title) ?> | Student Management</title>
        <link rel="stylesheet" href="assets/css/style.css">
    </head>
    <body>
    <div class="layout">
        <aside class="sidebar">
            <div class="brand"> <span>SMS</span> Student Portal</div>
            <p class="nav-label">MAIN MENU</p>
            <nav>
                <a class="<?= $current === 'dashboard.php' ? 'active' : '' ?>" href="dashboard.php">▦ Dashboard</a>
                <a class="<?= $current === 'students.php' ? 'active' : '' ?>" href="students.php">♙ Students</a>
                <a class="<?= $current === 'courses.php' ? 'active' : '' ?>" href="courses.php">▤ Courses</a>
                <a class="<?= $current === 'attendance.php' ? 'active' : '' ?>" href="attendance.php">◷ Attendance</a>
            </nav>
            <a class="logout-link" href="logout.php">↪ Logout</a>
        </aside>

        <main class="main-content">
            <header class="topbar">
                <div>
                    <h2><?= h($title) ?></h2>
                    <p>Student Management System</p>
                </div>
                <div class="user-info">
                    <div class="avatar">A</div>
                    <span><?= h($_SESSION['username'] ?? 'Admin') ?></span>
                </div>
            </header>
    <?php
}

function page_footer() {
    ?>
        </main>
    </div>
    <script src="assets/js/app.js"></script>
    </body>
    </html>
    <?php
}
?>
