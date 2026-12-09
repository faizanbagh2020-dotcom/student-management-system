<?php
require_once __DIR__ . "/student-management/config/database.php";

$username = "admin";
$email = "admin@gmail.com";
$password = "Admin@123";
$hash = password_hash($password, PASSWORD_DEFAULT);
$role = "Admin";

// Check whether admin already exists
$stmt = $conn->prepare("SELECT user_id FROM users WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();

$result = $stmt->get_result();

if ($result->num_rows > 0) {

    // Update existing admin password
    $user = $result->fetch_assoc();

    $update = $conn->prepare(
        "UPDATE users SET password_hash = ?, is_active = 1 WHERE user_id = ?"
    );

    $update->bind_param("si", $hash, $user['user_id']);
    $update->execute();

    echo "Admin password updated successfully!";

} else {

    // Create new admin account
    $insert = $conn->prepare(
        "INSERT INTO users (username, email, password_hash, role)
         VALUES (?, ?, ?, ?)"
    );

    $insert->bind_param("ssss", $username, $email, $hash, $role);
    $insert->execute();

    echo "Admin account created successfully!";
}
?>