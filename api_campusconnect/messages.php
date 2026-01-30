<?php
require_once 'config.php';

// Get messages for a user
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if (!isset($_GET['user_id'])) {
        sendResponse(400, "User ID is required");
    }
    
    $user_id = validateInput($_GET['user_id']);
    
    // Get conversations list
    $query = "SELECT 
                u.id as other_user_id,
                u.full_name,
                u.nim,
                m.message,
                m.created_at,
                (SELECT COUNT(*) FROM messages WHERE receiver_id = ? AND sender_id = u.id AND is_read = FALSE) as unread_count
              FROM messages m
              JOIN users u ON (m.sender_id = u.id OR m.receiver_id = u.id) AND u.id != ?
              WHERE (m.sender_id = ? OR m.receiver_id = ?)
              GROUP BY u.id
              ORDER BY m.created_at DESC";
    
    $stmt = $conn->prepare($query);
    $stmt->bind_param("iiii", $user_id, $user_id, $user_id, $user_id);
    $stmt->execute();
    $result = $stmt->get_result();
    
    $conversations = [];
    while ($row = $result->fetch_assoc()) {
        $conversations[] = $row;
    }
    
    sendResponse(200, "Conversations retrieved", $conversations);
}

// Send message
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    if (!isset($data['sender_id']) || !isset($data['receiver_id']) || !isset($data['message'])) {
        sendResponse(400, "Sender ID, receiver ID, and message are required");
    }
    
    $sender_id = validateInput($data['sender_id']);
    $receiver_id = validateInput($data['receiver_id']);
    $message = validateInput($data['message']);
    
    $stmt = $conn->prepare("INSERT INTO messages (sender_id, receiver_id, message) VALUES (?, ?, ?)");
    $stmt->bind_param("iis", $sender_id, $receiver_id, $message);
    
    if ($stmt->execute()) {
        sendResponse(201, "Pesan berhasil dikirim", [
            'message_id' => $stmt->insert_id
        ]);
    } else {
        sendResponse(500, "Gagal mengirim pesan: " . $stmt->error);
    }
}
?>