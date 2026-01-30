<?php
require_once 'config.php';

// Get user profile
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if (!isset($_GET['user_id'])) {
        sendResponse(400, "User ID is required");
    }
    
    $user_id = validateInput($_GET['user_id']);
    
    $stmt = $conn->prepare("SELECT id, nim, full_name, email, role, profile_image, created_at FROM users WHERE id = ?");
    $stmt->bind_param("i", $user_id);
    $stmt->execute();
    $result = $stmt->get_result();
    
    if ($result->num_rows === 0) {
        sendResponse(404, "User not found");
    }
    
    $user = $result->fetch_assoc();
    
    // Get user stats
    $stats_stmt = $conn->prepare("
        SELECT 
            (SELECT COUNT(*) FROM articles WHERE user_id = ?) as article_count,
            (SELECT COUNT(*) FROM messages WHERE sender_id = ?) as sent_message_count,
            (SELECT COUNT(*) FROM messages WHERE receiver_id = ?) as received_message_count
    ");
    $stats_stmt->bind_param("iii", $user_id, $user_id, $user_id);
    $stats_stmt->execute();
    $stats = $stats_stmt->get_result()->fetch_assoc();
    
    sendResponse(200, "Profile retrieved", [
        'user' => $user,
        'stats' => $stats
    ]);
}

// Update profile
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    if (!isset($data['user_id'])) {
        sendResponse(400, "User ID is required");
    }
    
    $user_id = validateInput($data['user_id']);
    $full_name = isset($data['full_name']) ? validateInput($data['full_name']) : null;
    $email = isset($data['email']) ? validateInput($data['email']) : null;
    $profile_image = isset($data['profile_image']) ? validateInput($data['profile_image']) : null;
    
    // Build dynamic update query
    $updates = [];
    $params = [];
    $types = "";
    
    if ($full_name) {
        $updates[] = "full_name = ?";
        $params[] = $full_name;
        $types .= "s";
    }
    
    if ($email) {
        $updates[] = "email = ?";
        $params[] = $email;
        $types .= "s";
    }
    
    if ($profile_image) {
        $updates[] = "profile_image = ?";
        $params[] = $profile_image;
        $types .= "s";
    }
    
    if (empty($updates)) {
        sendResponse(400, "No fields to update");
    }
    
    $params[] = $user_id;
    $types .= "i";
    
    $query = "UPDATE users SET " . implode(", ", $updates) . " WHERE id = ?";
    $stmt = $conn->prepare($query);
    $stmt->bind_param($types, ...$params);
    
    if ($stmt->execute()) {
        sendResponse(200, "Profil berhasil diupdate");
    } else {
        sendResponse(500, "Gagal mengupdate profil: " . $stmt->error);
    }
}
?>