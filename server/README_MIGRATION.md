# Migration từ Firestore sang SQL Server

Hướng dẫn chi tiết để migrate dữ liệu từ Firebase Firestore sang SQL Server.

## Yêu cầu

- Node.js (đã cài đặt)
- SQL Server 2019 hoặc mới hơn
- SQL Server Management Studio (SSMS) hoặc Azure Data Studio
- Quyền truy cập vào Firebase Admin SDK
- Quyền tạo database và tables trong SQL Server

## Bước 1: Cài đặt SQL Server

### Windows:
1. Tải SQL Server Developer Edition từ: https://www.microsoft.com/en-us/sql-server/sql-server-downloads
2. Cài đặt với các tùy chọn mặc định
3. Ghi nhớ server name (thường là `localhost` hoặc `.\SQLEXPRESS`)
4. Đặt password cho user `sa` hoặc tạo user mới

### Hoặc sử dụng Docker:
```bash
docker run -e "ACCEPT_EULA=Y" -e "SA_PASSWORD=YourStrong@Passw0rd" -p 1433:1433 --name sqlserver -d mcr.microsoft.com/mssql/server:2019-latest
```

## Bước 2: Tạo Database và Schema

1. Mở SQL Server Management Studio hoặc Azure Data Studio
2. Kết nối với SQL Server instance của bạn
3. Chạy file `sql_schema.sql` để tạo database và các tables:

```sql
-- Trong SSMS hoặc Azure Data Studio:
-- File -> Open -> sql_schema.sql
-- Execute (hoặc nhấn F5)
```

Hoặc sử dụng sqlcmd:
```cmd
sqlcmd -S localhost -U sa -P YourPassword -i sql_schema.sql
```

## Bước 3: Cài đặt Dependencies

```bash
cd server
npm install mssql dotenv
```

## Bước 4: Cấu hình môi trường

1. Tạo file `.env` trong thư mục `server`:
```bash
copy .env.example .env
```

2. Chỉnh sửa file `.env` với thông tin SQL Server của bạn:
```env
SQL_USER=sa
SQL_PASSWORD=YourStrong@Passw0rd
SQL_SERVER=localhost
SQL_DATABASE=smart_travel_db
SQL_ENCRYPT=true
SQL_TRUST_SERVER_CERTIFICATE=true
```

**Lưu ý:**
- Nếu sử dụng SQL Server local, đặt `SQL_TRUST_SERVER_CERTIFICATE=true`
- Nếu sử dụng Azure SQL, đặt `SQL_ENCRYPT=true` và `SQL_TRUST_SERVER_CERTIFICATE=false`

## Bước 5: Kiểm tra kết nối

Tạo file test đơn giản để kiểm tra kết nối:

```javascript
// test_connection.js
const sql = require('mssql');
require('dotenv').config();

const config = {
  user: process.env.SQL_USER,
  password: process.env.SQL_PASSWORD,
  server: process.env.SQL_SERVER,
  database: process.env.SQL_DATABASE,
  options: {
    encrypt: true,
    trustServerCertificate: true
  }
};

async function testConnection() {
  try {
    await sql.connect(config);
    console.log('✓ Connected to SQL Server successfully!');
    await sql.close();
  } catch (err) {
    console.error('✗ Connection failed:', err);
  }
}

testConnection();
```

Chạy test:
```bash
node test_connection.js
```

## Bước 6: Chạy Migration

```bash
node migrate_to_sql.js
```

Script sẽ:
1. Kết nối với Firebase Firestore
2. Kết nối với SQL Server
3. Migrate từng collection theo thứ tự:
   - Categories
   - Users
   - Places
   - Lodgings
   - Tours
   - Flights
   - Deals
   - Lodging Deals
   - Baggage Options
   - Itineraries

## Bước 7: Kiểm tra dữ liệu

Sau khi migration xong, kiểm tra dữ liệu trong SQL Server:

```sql
USE smart_travel_db;
GO

-- Kiểm tra số lượng records
SELECT 'Categories' as TableName, COUNT(*) as Count FROM Categories
UNION ALL
SELECT 'Users', COUNT(*) FROM Users
UNION ALL
SELECT 'Places', COUNT(*) FROM Places
UNION ALL
SELECT 'Lodgings', COUNT(*) FROM Lodgings
UNION ALL
SELECT 'Tours', COUNT(*) FROM Tours
UNION ALL
SELECT 'Flights', COUNT(*) FROM Flights
UNION ALL
SELECT 'Deals', COUNT(*) FROM Deals
UNION ALL
SELECT 'LodgingDeals', COUNT(*) FROM LodgingDeals
UNION ALL
SELECT 'BaggageOptions', COUNT(*) FROM BaggageOptions
UNION ALL
SELECT 'Itineraries', COUNT(*) FROM Itineraries;

-- Xem dữ liệu mẫu
SELECT TOP 10 * FROM Categories;
SELECT TOP 10 * FROM Lodgings;
SELECT TOP 10 * FROM Tours;
```

## Xử lý lỗi thường gặp

### 1. Lỗi kết nối
```
ConnectionError: Failed to connect to localhost:1433
```
**Giải pháp:**
- Kiểm tra SQL Server đang chạy
- Kiểm tra firewall cho phép port 1433
- Kiểm tra TCP/IP được bật trong SQL Server Configuration Manager

### 2. Lỗi xác thực
```
Login failed for user 'sa'
```
**Giải pháp:**
- Kiểm tra username và password trong `.env`
- Đảm bảo SQL Server Authentication được bật
- Reset password nếu cần

### 3. Lỗi database không tồn tại
```
Cannot open database "smart_travel_db"
```
**Giải pháp:**
- Chạy lại `sql_schema.sql` để tạo database

### 4. Lỗi Foreign Key constraint
```
The INSERT statement conflicted with the FOREIGN KEY constraint
```
**Giải pháp:**
- Dữ liệu tham chiếu không đúng
- Kiểm tra thứ tự migration (categories phải được migrate trước places)

## Rollback (Nếu cần)

Để xóa toàn bộ dữ liệu và bắt đầu lại:

```sql
USE smart_travel_db;
GO

-- Xóa toàn bộ dữ liệu (giữ schema)
DELETE FROM Itineraries;
DELETE FROM LodgingDeals;
DELETE FROM BaggageOptions;
DELETE FROM Deals;
DELETE FROM Flights;
DELETE FROM Tours;
DELETE FROM Lodgings;
DELETE FROM Places;
DELETE FROM Users;
DELETE FROM Categories;

-- Hoặc xóa toàn bộ database
-- DROP DATABASE smart_travel_db;
```

## Tối ưu hóa sau Migration

Sau khi migration xong, chạy các lệnh tối ưu:

```sql
-- Update statistics
UPDATE STATISTICS Categories;
UPDATE STATISTICS Users;
UPDATE STATISTICS Places;
UPDATE STATISTICS Lodgings;
UPDATE STATISTICS Tours;
UPDATE STATISTICS Flights;
UPDATE STATISTICS Deals;
UPDATE STATISTICS LodgingDeals;
UPDATE STATISTICS BaggageOptions;
UPDATE STATISTICS Itineraries;

-- Rebuild indexes
ALTER INDEX ALL ON Categories REBUILD;
ALTER INDEX ALL ON Places REBUILD;
ALTER INDEX ALL ON Lodgings REBUILD;
ALTER INDEX ALL ON Tours REBUILD;
```

## Lưu ý quan trọng

1. **Backup Firestore:** Đảm bảo bạn có backup Firestore trước khi migrate
2. **Test trước:** Test migration trên môi trường dev/staging trước
3. **Downtime:** Cân nhắc maintenance window nếu migrate production data
4. **Data validation:** So sánh số lượng records giữa Firestore và SQL Server
5. **Performance:** Script có thể chạy lâu với dữ liệu lớn, cân nhắc batch processing

## Hỗ trợ

Nếu gặp vấn đề, kiểm tra:
- Log từ script migration
- SQL Server Error Log
- Firebase Admin SDK configuration
- Network connectivity giữa app và SQL Server

## Tiếp theo

Sau khi migration xong, bạn cần:
1. Cập nhật Flutter app để kết nối với SQL Server (thông qua REST API backend)
2. Tạo API endpoints để thay thế Firestore queries
3. Test toàn bộ functionality
4. Monitor performance và tối ưu queries nếu cần
