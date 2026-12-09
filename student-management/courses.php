<?php
require_once "config/database.php";
require_login();

$message = "";
$error = "";

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $code = trim($_POST['course_code']);
    $title = trim($_POST['course_title']);
    $department = (int)$_POST['department_id'];
    $hours = (int)$_POST['credit_hours'];

    $stmt = $conn->prepare(
        "INSERT INTO courses (course_code, course_title, department_id, credit_hours)
         VALUES (?, ?, ?, ?)"
    );

    $stmt->bind_param("ssii", $code, $title, $department, $hours);

    if ($stmt->execute()) {
        $message = "Course added successfully!";
    } else {
        $error = "Unable to add course. Course code may already exist.";
    }
}

$departments = $conn->query("SELECT department_id, department_name FROM departments");

$courses = $conn->query(
    "SELECT c.*, d.department_name
     FROM courses c
     JOIN departments d ON c.department_id = d.department_id
     ORDER BY c.course_id DESC"
);

page_header("Courses Management");
?>

<div class="panel">
    <h3>Add New Course</h3>

    <?php if ($message): ?>
        <div class="alert success"><?= h($message) ?></div>
    <?php endif; ?>

    <?php if ($error): ?>
        <div class="alert error"><?= h($error) ?></div>
    <?php endif; ?>

    <form method="POST" class="form-grid">
        <div>
            <label>Course Code</label>
            <input name="course_code" placeholder="CS401" required>
        </div>

        <div>
            <label>Course Title</label>
            <input name="course_title" placeholder="Database Management" required>
        </div>

        <div>
            <label>Department</label>
            <select name="department_id" required>
                <option value="">Select Department</option>
                <?php while ($d = $departments->fetch_assoc()): ?>
                    <option value="<?= h($d['department_id']) ?>">
                        <?= h($d['department_name']) ?>
                    </option>
                <?php endwhile; ?>
            </select>
        </div>

        <div>
            <label>Credit Hours</label>
            <input type="number" name="credit_hours" min="1" max="10" value="3" required>
        </div>

        <div class="form-action">
            <button type="submit" class="btn primary">+ Add Course</button>
        </div>
    </form>
</div>

<div class="panel">
    <h3>Available Courses</h3>

    <input type="text" id="tableSearch" class="search-input"
           placeholder="Search courses...">

    <div class="table-wrap">
        <table id="dataTable">
            <thead>
                <tr>
                    <th>Course Code</th>
                    <th>Course Title</th>
                    <th>Department</th>
                    <th>Credit Hours</th>
                </tr>
            </thead>
            <tbody>
            <?php while ($c = $courses->fetch_assoc()): ?>
                <tr>
                    <td><?= h($c['course_code']) ?></td>
                    <td><?= h($c['course_title']) ?></td>
                    <td><?= h($c['department_name']) ?></td>
                    <td><?= h($c['credit_hours']) ?></td>
                </tr>
            <?php endwhile; ?>
            </tbody>
        </table>
    </div>
</div>

<?php page_footer(); ?>