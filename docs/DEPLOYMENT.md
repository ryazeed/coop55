# E-COOP — Deployment Guide

How to run E-COOP on a personal computer and how to publish it on a Linux server.

> Documentation only. This file is not loaded by any page or script.

---

## 1. Requirements

| Component | Version |
|---|---|
| PHP | 8.x with `pdo_mysql`, `mbstring`, `gd` (and `curl`, optional) |
| Database | MariaDB 10.4+ or MySQL 8 |
| Web server | Apache (uses the `.htaccess` files) or the PHP built-in server with `router.php` |

GitHub Pages can show the HTML pages only: it cannot run PHP or MySQL, so sign-in and data do not work there.

---

## 2. Local — Windows with XAMPP

### Option A: one double-click
1. Extract the project anywhere.
2. Double-click `START-E-COOP.bat`. It starts MySQL, creates the database the first time and opens `http://localhost:8000`.
3. Keep the black window open while using the site.

### Option B: Apache
1. Copy the folder to `C:\xampp\htdocs\coop55`.
2. In the XAMPP Control Panel start **Apache** and **MySQL**.
3. Open `http://localhost/coop55/install.php` once and press **Install**.
4. Open `http://localhost/coop55/`.

If Apache runs on another port (check the *Port(s)* column in XAMPP, for example `8080`), add it to the address: `http://localhost:8080/coop55/`.

### Option C: VS Code
1. Start only **MySQL** in XAMPP.
2. **Terminal → Run Task… → Start E-COOP**, or run `C:\xampp\php\php.exe -S localhost:8000 router.php`.
3. Open `http://localhost:8000/install.php` once, then `http://localhost:8000`.

### Common problems
| Problem | Fix |
|---|---|
| `ERR_CONNECTION_REFUSED` | Apache is not running, or it runs on another port |
| "E-COOP cannot start" | Start MySQL and open `install.php` |
| MySQL does not start (port 3306 busy) | Close the other MySQL, or change `db_port` in `api/config.php` |
| Apache does not start (port 80 busy) | Another web server (for example IIS) uses port 80: stop it or run Apache on 8080 |
| Blank or old page | Open the site through `http://localhost/...`, not the file, and press Ctrl+F5 |

---

## 3. Linux server (Ubuntu + Apache)

### 3.1 Install the software
```bash
sudo apt update
sudo apt install -y apache2 mariadb-server php libapache2-mod-php php-mysql php-mbstring php-gd php-curl php-xml git
```

### 3.2 Get the project
```bash
cd /var/www
sudo git clone <repository-url> ecoop
sudo chown -R www-data:www-data /var/www/ecoop/storage
```

### 3.3 Database user
```bash
sudo mysql -e "CREATE USER 'ecoop'@'localhost' IDENTIFIED BY '<strong-password>';
GRANT ALL ON ecoop.* TO 'ecoop'@'localhost';
SET GLOBAL event_scheduler = ON;"
```

### 3.4 Create the database
Import the script from the terminal:
```bash
mysql -u ecoop -p < /var/www/ecoop/database/ecoop.sql
```
Then **delete `install.php`** from the server: on a public server anyone could open it and reset the database.
```bash
sudo rm /var/www/ecoop/install.php
```

### 3.5 Apache site
`/etc/apache2/sites-available/ecoop.conf`:
```apache
<VirtualHost *:80>
    ServerName <your-domain>
    DocumentRoot /var/www/ecoop
    <Directory /var/www/ecoop>
        AllowOverride All
        Require all granted
    </Directory>
    SetEnv ECOOP_DB_USER ecoop
    SetEnv ECOOP_DB_PASS <strong-password>
</VirtualHost>
```
```bash
sudo a2ensite ecoop
sudo systemctl reload apache2
```
`AllowOverride All` is required: the `.htaccess` files block the private folders (`storage/`, `database/`, `api/lib/`). The password is set here so `api/config.php` and the repository never contain it.

### 3.6 Firewall and HTTPS
- Open ports **80** and **443** in the cloud provider's firewall and on the server.
- Free HTTPS certificate:
```bash
sudo apt install -y certbot python3-certbot-apache
sudo certbot --apache -d <your-domain>
```

### 3.7 Updating
```bash
cd /var/www/ecoop && sudo git pull
sudo rm -f install.php
```

---

## 4. Security checklist before going public

- [ ] `install.php` removed from the server
- [ ] Dedicated database user with a strong password (not `root` without a password)
- [ ] HTTPS enabled
- [ ] Only ports 80/443 open
- [ ] `AllowOverride All` set so the `.htaccess` rules work
- [ ] Demo passwords changed or demo accounts removed if real data will be stored
- [ ] Regular database backups (see `docs/DATABASE.md`)
