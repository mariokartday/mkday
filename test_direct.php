<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);

echo "Test direct de get_mkbet.php<br><br>";

// Simuler l'appel
$_GET['action'] = 'paris_annee';
$_GET['annee'] = 2025;

include 'get_mkbet.php';
?>
