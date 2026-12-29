# 腾讯云 Debian 12 搭建 vsftpd 服务及客户端配置指南

本文档记录了在腾讯云 Debian 12 (bookworm) 服务器上搭建多用户隔离的 FTP 服务器（vsftpd），以及使用 Arch Linux (FileZilla) 客户端连接和配置的完整过程。

## 一、服务端环境与目标

- **操作系统**：Debian 12 (bookworm)
- **服务器公网 IP**：175.178.230.127（示例，请以实际为准）
- **FTP 软件**：vsftpd
- **用户与目录隔离需求**：
  - qjh 用户登录后，读写 /home/qjh（即 chroot 到 qjh 目录）
  - tongtong 用户登录后，读写 /home/tongtong（即 chroot 到 tongtong 目录）
- **普通运维用户**：keer（拥有 sudo 权限，家目录 /home/keer）

## 二、服务端搭建步骤

### 1. 安装 vsftpd

```bash
sudo apt update
sudo apt install vsftpd -y
sudo apt install ftp -y
```

### 2. 备份并写入核心配置
```bash
sudo cp /etc/vsftpd.conf /etc/vsftpd.conf.bak

sudo tee /etc/vsftpd.conf > /dev/null <<'CONF'
listen=YES
listen_ipv6=NO
anonymous_enable=NO
local_enable=YES
write_enable=YES
local_umask=022
chroot_local_user=YES
allow_writeable_chroot=YES
pasv_enable=YES
pasv_min_port=30000
pasv_max_port=31000
userlist_enable=YES
userlist_file=/etc/vsftpd.userlist
userlist_deny=NO
CONF
```

### 3. 创建 FTP 用户并设置权限
```bash
sudo useradd -m -s /usr/sbin/nologin qjh
sudo useradd -m -s /usr/sbin/nologin tongtong
sudo passwd qjh
sudo passwd tongtong
echo "qjh" | sudo tee -a /etc/vsftpd.userlist
echo "tongtong" | sudo tee -a /etc/vsftpd.userlist
sudo chown qjh:qjh /home/qjh
sudo chmod 755 /home/qjh
sudo chown tongtong:tongtong /home/tongtong
sudo chmod 755 /home/tongtong
```

### 4. 开放防火墙与腾讯云安全组

腾讯云安全组入站规则：

- TCP 21 端口
- TCP 30000-31000 端口范围

系统防火墙（如启用了 `ufw`, `sudo apt install ufw -y`）：
```bash
sudo ufw allow 21/tcp
sudo ufw allow 30000:31000/tcp
```

### 5. 启动并验证服务
```bash
sudo systemctl restart vsftpd
sudo systemctl enable vsftpd
sudo systemctl status vsftpd
```

## 三、常见排错记录

### 问题 1：本地 ftp localhost 登录报 530 Login incorrect

原因：创建用户时指定了 `/usr/sbin/nologin`，Debian 的 vsftpd 默认 PAM 配置会检查 shell，导致 nologin 用户被拒绝。

解决方案（推荐注释 PAM 中的 shell 检查）：
```bash
grep pam_shells /etc/pam.d/vsftpd
sudo sed -i 's/^auth.*pam_shells.so/#&/' /etc/pam.d/vsftpd
sudo systemctl restart vsftpd
```

补充检查：
```bash
grep qjh /etc/ftpusers
sudo sed -i '/^qjh$/d' /etc/ftpusers
```
