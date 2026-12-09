<?php
require_once "config/database.php";

$username = "admin";
$email = "admin@gmail.com";
$password = "Admin@123";

$hash = password_hash($password, PASSWORD_DEFAULT);
$role = "Admin";

$stmt = $conn->prepare(
    "INSERT INTO users (username, email, password_hash, role)
     VALUES (?, ?, ?, ?)"
);

$stmt->bind_param("ssss", $username, $email, $hash, $role);

if ($stmt->execute()) {
    echo "Admin account created successfully!";
    echo "<br>Email: admin@gmail.com";
    echo "<br>Password: Admin@123";
} else {
    echo "Error: " . h($stmt->error);
}
?>