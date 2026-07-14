# SimpleStorage

SimpleStorage là một ứng dụng lưu trữ và chia sẻ file dạng web, bao gồm backend Java Spring Boot và giao diện web tĩnh.

## Tính năng chính
- Đăng ký / đăng nhập người dùng
- Tải lên và quản lý file
- Phân quyền người dùng (admin, user, guest)
- Quản lý thư mục và file
- Xem thống kê và báo cáo

## Công nghệ sử dụng
- Java 21
- Spring Boot 4.x
- Spring Security
- Spring Data JPA
- MySQL
- Maven

## Cấu trúc thư mục
- backend-java/: mã nguồn backend Spring Boot
- data/: file SQL backup và restore cho MySQL
- reports/: tài liệu và báo cáo đồ án
- src/: tài nguyên web tĩnh

## Yêu cầu hệ thống
- Java 21
- Maven
- MySQL Server
- Git

## Cài đặt
1. Cài đặt MySQL và tạo database `simple_storage`
2. Chỉnh sửa thông tin kết nối trong:
   - backend-java/src/main/resources/application.properties
3. Chạy backend:
   ```powershell
   cd backend-java
   .\mvnw.cmd spring-boot:run
   ```
4. Mở trình duyệt tại:
   - http://localhost:5000

## Cấu hình cơ sở dữ liệu
Mặc định project đang cấu hình như sau:
```properties
spring.datasource.url=jdbc:mysql://localhost:3306/simple_storage?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
spring.datasource.username=root
spring.datasource.password=theplain
```

Nếu cần, hãy thay đổi cho phù hợp với máy của bạn.

## Chạy bằng script
```powershell
cd ..
.\start_server.bat
```

## License
Dự án này được tạo cho mục đích học tập và đồ án.
