<?php
require_once "config/database.php";
require_login();

$message = "";
$error = "";

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $enrollment = (int)$_POST['enrollment_id'];
    $date = $_POST['attendance_date'];
    $status = $_POST['attendance_status'];
    $allowed = ['Present', 'Absent', 'Late', 'Excused'];

    if (!in_array($status, $allowed, true)) {
        $error = "Invalid attendance status.";
    } else {
        $stmt = $conn->prepare(
            "INSERT INTO attendance
             (enrollment_id, attendance_date, attendance_status)
             VALUES (?, ?, ?)"
        );

        $stmt->bind_param("iss", $enrollment, $date, $status);

        if ($stmt->execute()) {
            $message = "Attendance recorded successfully!";
        } else {
            $error = "Unable to record attendance. This enrollment may already have attendance for this date.";
        }
    }
}

$enrollments = $conn->query(
    "SELECT e.enrollment_id, s.registration_no,
            s.first_name, s.last_name, c.course_title
     FROM enrollments e
     JOIN students s ON e.student_id = s.student_id
     JOIN courses c ON e.course_id = c.course_id
     WHERE e.status = 'Enrolled'
     ORDER BY s.first_name"
);

$records = $conn->query(
    "SELECT a.attendance_date, a.attendance_status,
            s.registration_no, s.first_name, s.last_name,
            c.course_title
     FROM attendance a
     JOIN enrollments e ON a.enrollment_id = e.enrollment_id
     JOIN students s ON e.student_id = s.student_id
     JOIN courses c ON e.course_id = c.course_id
     ORDER BY a.attendance_date DESC, a.attendance_id DESC"
);

page_header("Attendance Management");
?>

<div class="panel">
    <h3>Mark Student Attendance</h3>

    <?php if ($message): ?>
        <div class="alert success"><?= h($message) ?></div>
    <?php endif; ?>

    <?php if ($error): ?>
        <div class="alert error"><?= h($error) ?></div>
    <?php endif; ?>

    <form method="POST" class="form-grid">
        <div class="wide">
            <label>Student / Course Enrollment</label>
            <select name="enrollment_id" required>
                <option value="">Select Enrollment</option>
                <?php while ($e = $enrollments->fetch_assoc()): ?>
                    <option value="<?= h($e['enrollment_id']) ?>">
                        <?= h($e['registration_no'] . ' - ' .
                            $e['first_name'] . ' ' . $e['last_name'] .
                            ' - ' . $e['course_title']) ?>
                    </option>
                <?php endwhile; ?>
            </select>
        </div>

        <div>
            <label>Attendance Date</label>
            <input type="date" name="attendance_date"
                   value="<?= date('Y-m-d') ?>" required>
        </div>

        <div>
            <label>Status</label>
            <select name="attendance_status" required>
                <option value="Present">Present</option>
                <option value="Absent">Absent</option>
                <option value="Late">Late</option>
                <option value="Excused">Excused</option>
            </select>
        </div>

        <div class="form-action">
            <button type="submit" class="btn primary">Save Attendance</button>
        </div>
    </form>
</div>

<div class="panel">
    <h3>Attendance Records</h3>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Date</th>
                    <th>Registration No.</th>
                    <th>Student</th>
                    <th>Course</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
            <?php while ($r = $records->fetch_assoc()): ?>
                <tr>
                    <td><?= h($r['attendance_date']) ?></td>
                    <td><?= h($r['registration_no']) ?></td>
                    <td><?= h($r['first_name'] . ' ' . $r['last_name']) ?></td>
                    <td><?= h($r['course_title']) ?></td>
                    <td><span class="status"><?= h($r['attendance_status']) ?></span></td>
                </tr>
            <?php endwhile; ?>
            </tbody>
        </table>
    </div>
</div>

<?php page_footer(); ?>