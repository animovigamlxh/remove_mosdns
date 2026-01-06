sudo bash -c '
# 1. 停止并禁用服务
systemctl stop mosdns-x 2>/dev/null || true
systemctl disable mosdns-x 2>/dev/null || true

# 2. 强制杀掉残留进程
pkill -9 mosdns-x 2>/dev/null || true

# 3. 解除文件锁定属性（防止无法修改 resolv.conf）
chattr -i /etc/resolv.conf 2>/dev/null || true
chattr -a /etc/resolv.conf 2>/dev/null || true

# 4. 直接写入 Google 和 Cloudflare DNS
echo -e "nameserver 8.8.8.8\nnameserver 1.1.1.1" > /etc/resolv.conf
chmod 644 /etc/resolv.conf

# 5. 清理文件
rm -f /etc/systemd/system/mosdns-x.service
rm -rf /etc/mosdns-x /var/log/mosdns-x /usr/local/bin/mosdns-x
systemctl daemon-reload

echo "卸载成功！已将系统 DNS 修改为 8.8.8.8 和 1.1.1.1"
echo "测试解析结果："
nslookup google.com | head -n 5
'
