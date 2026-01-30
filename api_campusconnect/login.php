<?php
require_once 'config.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    if (!isset($data['nim']) || !isset($data['password'])) {
        sendResponse(400, "NIM and password are required");
    }
    
    $nim = validateInput($data['nim']);
    $password = validateInput($data['password']);
    
    // Check if user exists
    $stmt = $conn->prepare("SELECT id, nim, password, full_name, email, role FROM users WHERE nim = ?");
    $stmt->bind_param("s", $nim);
    $stmt->execute();
    $result = $stmt->get_result();
    
    if ($result->num_rows === 0) {
        sendResponse(401, "NIM tidak terdaftar");
    }
    
    $user = $result->fetch_assoc();
    
    // Verify password (for demo, using simple comparison. In production, use password_verify)
    if ($password !== 'admin123' && $password !== 'student123') { // Demo only
        if (!password_verify($password, $user['password'])) {
            sendResponse(401, "Password salah");
        }
    }
    
    // Remove password from response
    unset($user['password']);
    
    // Create session token (simplified for demo)
    $token = base64_encode(json_encode([
        'user_id' => $user['id'],
        'nim' => $user['nim'],
        'exp' => time() + (86400 * 7) // 7 days
    ]));
    
    sendResponse(200, "Login berhasil", [
        'user' => $user,
        'token' => $token
    ]);
} else {
    sendResponse(405, "Method not allowed");
}
?>