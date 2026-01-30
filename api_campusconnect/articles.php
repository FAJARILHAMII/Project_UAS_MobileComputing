<?php
require_once 'config.php';

// Get all articles
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $query = "SELECT a.*, u.full_name as author_name, u.nim as author_nim 
              FROM articles a 
              JOIN users u ON a.user_id = u.id 
              WHERE a.is_published = TRUE 
              ORDER BY a.created_at DESC";
    
    $result = $conn->query($query);
    
    $articles = [];
    while ($row = $result->fetch_assoc()) {
        $articles[] = $row;
    }
    
    sendResponse(200, "Articles retrieved successfully", $articles);
}

// Create new article
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    // Validate token/authentication (simplified)
    if (!isset($data['user_id']) || !isset($data['title']) || !isset($data['content'])) {
        sendResponse(400, "User ID, title, and content are required");
    }
    
    $user_id = validateInput($data['user_id']);
    $title = validateInput($data['title']);
    $content = validateInput($data['content']);
    $category = isset($data['category']) ? validateInput($data['category']) : 'General';
    $image_url = isset($data['image_url']) ? validateInput($data['image_url']) : null;
    
    $stmt = $conn->prepare("INSERT INTO articles (user_id, title, content, category, image_url) VALUES (?, ?, ?, ?, ?)");
    $stmt->bind_param("issss", $user_id, $title, $content, $category, $image_url);
    
    if ($stmt->execute()) {
        $article_id = $stmt->insert_id;
        
        // Get the created article with author info
        $article_query = "SELECT a.*, u.full_name as author_name, u.nim as author_nim 
                          FROM articles a 
                          JOIN users u ON a.user_id = u.id 
                          WHERE a.id = ?";
        $article_stmt = $conn->prepare($article_query);
        $article_stmt->bind_param("i", $article_id);
        $article_stmt->execute();
        $article = $article_stmt->get_result()->fetch_assoc();
        
        sendResponse(201, "Artikel berhasil dibuat", $article);
    } else {
        sendResponse(500, "Gagal membuat artikel: " . $stmt->error);
    }
}

// Update article
if ($_SERVER['REQUEST_METHOD'] === 'PUT') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    if (!isset($data['id']) || !isset($data['title']) || !isset($data['content'])) {
        sendResponse(400, "Article ID, title, and content are required");
    }
    
    $id = validateInput($data['id']);
    $title = validateInput($data['title']);
    $content = validateInput($data['content']);
    $category = isset($data['category']) ? validateInput($data['category']) : 'General';
    
    $stmt = $conn->prepare("UPDATE articles SET title = ?, content = ?, category = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?");
    $stmt->bind_param("sssi", $title, $content, $category, $id);
    
    if ($stmt->execute()) {
        if ($stmt->affected_rows > 0) {
            sendResponse(200, "Artikel berhasil diupdate");
        } else {
            sendResponse(404, "Artikel tidak ditemukan");
        }
    } else {
        sendResponse(500, "Gagal mengupdate artikel: " . $stmt->error);
    }
}

// Delete article
if ($_SERVER['REQUEST_METHOD'] === 'DELETE') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    if (!isset($data['id'])) {
        sendResponse(400, "Article ID is required");
    }
    
    $id = validateInput($data['id']);
    
    $stmt = $conn->prepare("DELETE FROM articles WHERE id = ?");
    $stmt->bind_param("i", $id);
    
    if ($stmt->execute()) {
        if ($stmt->affected_rows > 0) {
            sendResponse(200, "Artikel berhasil dihapus");
        } else {
            sendResponse(404, "Artikel tidak ditemukan");
        }
    } else {
        sendResponse(500, "Gagal menghapus artikel: " . $stmt->error);
    }
}
?>