<?php
require_once "config/database.php";
require_login();

$students = $conn->query("SELECT COUNT(*) AS total FROM students")->fetch_assoc()['total'];
$courses = $conn->query("SELECT COUNT(*) AS total FROM courses")->fetch_assoc()['total'];
$teachers = $conn->query("SELECT COUNT(*) AS total FROM instructors")->fetch_assoc()['total'];
$departments = $conn->query("SELECT COUNT(*) AS total FROM departments")->fetch_assoc()['total'];

$recent = $conn->query(
    "SELECT registration_no, first_name, last_name, email, status
     FROM students ORDER BY student_id DESC LIMIT 5"
);

page_header("Dashboard");
?>

<section class="welcome">
    <h1>Welcome to Student Management System 👋</h1>
    <p>Manage students, courses, teachers and attendance in one place.</p>
</section>

<div class="stats-grid">
    <div class="stat-card">
        <div class="stat-icon purple">♙</div>
        <p>Total Students</p>
        <h2><?= h($students) ?></h2>
    </div>

    <div class="stat-card">
        <div class="stat-icon blue">▤</div>
        <p>Total Courses</p>
        <h2><?= h($courses) ?></h2>
    </div>

    <div class="stat-card">
        <div class="stat-icon orange">♧</div>
        <p>Total Teachers</p>
        <h2><?= h($teachers) ?></h2>
    </div>

    <div class="stat-card">
        <div class="stat-icon green">▦</div>
        <p>Departments</p>
        <h2><?= h($departments) ?></h2>
    </div>
</div>

<div class="panel">
    <h3>Recently Registered Students</h3>
    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Registration No.</th>
                    <th>Student Name</th>
                    <th>Email</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
            <?php while ($row = $recent->fetch_assoc()): ?>
                <tr>
                    <td><?= h($row['registration_no']) ?></td>
                    <td><?= h($row['first_name'] . ' ' . $row['last_name']) ?></td>
                    <td><?= h($row['email']) ?></td>
                    <td><span class="status"><?= h($row['status']) ?></span></td>
                </tr>
            <?php endwhile; ?>
            </tbody>
        </table>
    </div>
</div>

<?php page_footer(); ?>