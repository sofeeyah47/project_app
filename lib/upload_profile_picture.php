<?php
header('Content-Type: application/json');

$host = '172.18.111.42';
$dbname = '6520310003_flutter';
$user = '6520310003';
$pass = '6520310003';

if (!isset($_FILES['file']) || !isset($_POST['user_id'])) {
    echo json_encode(['success' => false, 'msg' => 'ไม่พบไฟล์หรือ user_id']);
    exit;
}

$user_id = intval($_POST['user_id']);
$file = $_FILES['file'];

$upload_dir = __DIR__ . '/';
if (!is_dir($upload_dir)) mkdir($upload_dir, 0777, true);

$ext = pathinfo($file['name'], PATHINFO_EXTENSION);
$filename = 'profile_' . $user_id . '_' . time() . '.' . $ext;
$filepath = $upload_dir . $filename;

if (move_uploaded_file($file['tmp_name'], $filepath)) {
    $file_url = "http://" . $_SERVER['HTTP_HOST'] . "/6520310003/html/upload/" . $filename;

    try {
        $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $user, $pass);
        $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

        $stmt = $pdo->prepare("UPDATE JobSeekers SET profile_picture = ? WHERE job_seeker_id = ?");
        $stmt->execute([$file_url, $user_id]);

        echo json_encode(['success' => true, 'url' => $file_url]);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'msg' => 'Database error: ' . $e->getMessage()]);
    }
} else {
    echo json_encode(['success' => false, 'msg' => 'ไม่สามารถอัปโหลดไฟล์ได้']);
}
