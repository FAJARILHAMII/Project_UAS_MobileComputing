<?php
require_once 'config.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    // Validate required fields
    $required = ['nim', 'full_name', 'email', 'password'];
    foreach ($required as $field) {
        if (!isset($data[$field]) || empty(trim($data[$field]))) {
            sendResponse(400, "$field is required");
        }
    }
    
    $nim = validateInput($data['nim']);
    $full_name = validateInput($data['full_name']);
    $email = validateInput($data['email']);
    $password = validateInput($data['password']);
    
    // Check if NIM already exists
    $check_stmt = $conn->prepare("SELECT id FROM users WHERE nim = ?");
    $check_stmt->bind_param("s", $nim);
    $check_stmt->execute();
    
    if ($check_stmt->get_result()->num_rows > 0) {
        sendResponse(409, "NIM sudah terdaftar");
    }
    
    // Hash password (in production)
    $hashed_password = password_hash($password, PASSWORD_DEFAULT);
    
    // Insert new user
    $stmt = $conn->prepare("INSERT INTO users (nim, full_name, email, password) VALUES (?, ?, ?, ?)");
    $stmt->bind_param("ssss", $nim, $full_name, $email, $hashed_password);
    
    if ($stmt->execute()) {
        $user_id = $stmt->insert_id;
        
        // Get the created user
        $user_stmt = $conn->prepare("SELECT id, nim, full_name, email, role FROM users WHERE id = ?");
        $user_stmt->bind_param("i", $user_id);
        $user_stmt->execute();
        $user = $user_stmt->get_result()->fetch_assoc();
        
        // Create token
        $token = base64_encode(json_encode([
            'user_id' => $user['id'],
            'nim' => $user['nim'],
            'exp' => time() + (86400 * 7)
        ]));
        
        sendResponse(201, "Registrasi berhasil", [
            'user' => $user,
            'token' => $token
        ]);
    } else {
        sendResponse(500, "Gagal melakukan registrasi: " . $stmt->error);
    }
} else {
    sendResponse(405, "Method not allowed");
}
?>