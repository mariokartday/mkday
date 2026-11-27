<?php
// Configuration de la base de données
define('DB_HOST', 'sql200.infinityfree.com'); // Remplacez par votre host
define('DB_NAME', 'if0_41481471_mk'); // Remplacez par votre nom de BDD
define('DB_USER', 'if0_41481471'); // Remplacez par votre utilisateur
define('DB_PASS', 'lVRKjGfFAp'); // Remplacez par votre mot de passe
define('DB_CHARSET', 'utf8mb4');

// Fonction de connexion à la base de données
function getDB() {
    try {
        $dsn = "mysql:host=" . DB_HOST . ";dbname=" . DB_NAME . ";charset=" . DB_CHARSET;
        $pdo = new PDO($dsn, DB_USER, DB_PASS, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false
        ]);
        return $pdo;
    } catch (PDOException $e) {
        die("Erreur de connexion à la base de données : " . $e->getMessage());
    }
}
?>
