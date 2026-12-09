<?php
require_once "config/database.php";
require_login();

$message = "";
$error = "";

if ($_SERVER["REQUEST_METHOD"] === "POST" && isset($_POST['add_student'])) {
    $reg = trim($_POST['registration_no']);
    $first = trim($_POST['first_name']);
    $last = trim($_POST['last_name']);
    $email = trim($_POST['email']);
    $phone = trim($_POST['phone']);
    $admission = $_POST['admission_date'];
    $program = (int)$_POST['program_id'];

    $stmt = $conn->prepare(
        "INSERT INTO students
        (registration_no, first_name, last_name, email, phone, admission_date, program_id)
        VALUES (?, ?, ?, ?, ?, ?, ?)"
    );

    $stmt->bind_param("ssssssi", $reg, $first, $last, $email, $phone, $admission, $program);

    if ($stmt->execute()) {
        $message = "Student registered successfully!";
    } else {
        $error = "Unable to add student. Check registration number and email.";
    }
}

if (isset($_GET['delete'])) {
    $id = (int)$_GET['delete'];
    $stmt = $conn->prepare("DELETE FROM students WHERE student_id = ?");
    $stmt->bind_param("i", $id);

    if ($stmt->execute()) {
        header("Location: students.php?deleted=1");
        exit;
    } else {
        $error = "This student cannot be deleted because related records exist.";
    }
}

if (isset($_GET['deleted'])) {
    $message = "Student deleted successfully.";
}

$programs = $conn->query("SELECT program_id, program_name FROM programs ORDER BY program_name");

$students = $conn->query(
    "SELECT s.*, p.program_name
     FROM students s
     JOIN programs p ON s.program_id = p.program_id
     ORDER BY s.student_id DESC"
);

page_header("Students Management");
?>

<div class="panel">
    <h3>Register New Student</h3>

    <?php if ($message): ?>
        <div class="alert success"><?= h($message) ?></div>
    <?php endif; ?>

    <?php if ($error): ?>
        <div class="alert error"><?= h($error) ?></div>
    <?php endif; ?>

    <form method="POST" class="form-grid">
        <input type="hidden" name="add_student" value="1">

        <div>
            <label>Registration Number</label>
            <input name="registration_no" placeholder="CS-2026-001" required>
        </div>

        <div>
            <label>First Name</label>
            <input name="first_name" placeholder="First name" required>
        </div>

        <div>
            <label>Last Name</label>
            <input name="last_name" placeholder="Last name" required>
        </div>

        <div>
            <label>Email</label>
            <input type="email" name="email" placeholder="student@gmail.com">
        </div>

        <div>
            <label>Phone</label>
            <input name="phone" placeholder="03XXXXXXXXX">
        </div>

        <div>
            <label>Admission Date</label>
            <input type="date" name="admission_date" required>
        </div>

        <div>
            <label>Degree Program</label>
            <select name="program_id" required>
                <option value="">Select Program</option>
                <?php while ($p = $programs->fetch_assoc()): ?>
                    <option value="<?= h($p['program_id']) ?>">
                        <?= h($p['program_name']) ?>
                    </option>
                <?php endwhile; ?>
            </select>
        </div>

        <div class="form-action">
            <button class="btn primary" type="submit">+ Register Student</button>
        </div>
    </form>
</div>

<div class="panel">
    <h3>All Students</h3>

    <input type="text" id="tableSearch" class="search-input"
           placeholder="Search students...">

    <div class="table-wrap">
        <table id="dataTable">
            <thead>
                <tr>
                    <th>Reg. No.</th>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Program</th>
                    <th>Semester</th>
                    <th>Status</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
            <?php while ($s = $students->fetch_assoc()): ?>
                <tr>
                    <td><?= h($s['registration_no']) ?></td>
                    <td><?= h($s['first_name'] . ' ' . $s['last_name']) ?></td>
                    <td><?= h($s['email']) ?></td>
                    <td><?= h($s['program_name']) ?></td>
                    <td><?= h($s['current_semester']) ?></td>
                    <td><?= h($s['status']) ?></td>
                    <td>
                        <a class="delete-link"
                           href="students.php?delete=<?= h($s['student_id']) ?>"
                           onclick="return confirm('Delete this student?')">Delete</a>
                    </td>
                </tr>
            <?php endwhile; ?>
            </tbody>
        </table>
    </div>
</div>

<?php page_footer(); ?>