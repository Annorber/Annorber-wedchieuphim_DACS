-- 1. Tạo Database
CREATE DATABASE DoAnCoSo;
GO

USE DoAnCoSo;
GO

-- =========================================
-- CỤM 1: QUẢN LÝ RẠP VÀ PHIM (DỮ LIỆU TĨNH)
-- =========================================

CREATE TABLE Phim (
    PhimID INT IDENTITY(1,1) PRIMARY KEY,
    TenPhim NVARCHAR(255) NOT NULL,
    TheLoai NVARCHAR(100),
    ThoiLuong INT, -- Tính bằng phút
    MoTa NVARCHAR(MAX),
    Poster VARCHAR(500)
);

CREATE TABLE PhongChieu (
    PhongID INT IDENTITY(1,1) PRIMARY KEY,
    TenPhong NVARCHAR(100) NOT NULL,
    TongSoGhe INT NOT NULL
);

CREATE TABLE Ghe (
    GheID INT IDENTITY(1,1) PRIMARY KEY,
    PhongID INT NOT NULL,
    TenGhe VARCHAR(10) NOT NULL,
    FOREIGN KEY (PhongID) REFERENCES PhongChieu(PhongID)
);

-- =========================================
-- CỤM 2: GIAO DỊCH ĐẶT VÉ (DỮ LIỆU ĐỘNG)
-- =========================================

CREATE TABLE NguoiDung (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    Email VARCHAR(255) UNIQUE NOT NULL,
    MatKhau VARCHAR(255) NOT NULL -- Sẽ lưu mật khẩu đã được mã hóa (Hash)
);

CREATE TABLE SuatChieu (
    SuatChieuID INT IDENTITY(1,1) PRIMARY KEY,
    PhimID INT NOT NULL,
    PhongID INT NOT NULL,
    ThoiGianChieu DATETIME NOT NULL,
    FOREIGN KEY (PhimID) REFERENCES Phim(PhimID),
    FOREIGN KEY (PhongID) REFERENCES PhongChieu(PhongID)
);

CREATE TABLE Ve (
    VeID INT IDENTITY(1,1) PRIMARY KEY,
    SuatChieuID INT NOT NULL,
    GheID INT NOT NULL,
    UserID INT NOT NULL,
    TrangThai NVARCHAR(50) DEFAULT N'Đang giữ chỗ', -- Đang giữ chỗ / Đã thanh toán / Đã hủy
    ThoiGianDat DATETIME DEFAULT GETDATE(),
    
    FOREIGN KEY (SuatChieuID) REFERENCES SuatChieu(SuatChieuID),
    FOREIGN KEY (GheID) REFERENCES Ghe(GheID),
    FOREIGN KEY (UserID) REFERENCES NguoiDung(UserID),
    
    -- CHỐT CHẶN QUAN TRỌNG NHẤT: Tránh trùng lặp vé
    CONSTRAINT UQ_SuatChieu_Ghe UNIQUE (SuatChieuID, GheID)
);

-- =========================================
-- CỤM 3: PHỤC VỤ AI & DASHBOARD AN NINH
-- =========================================

CREATE TABLE NhatKyTruyCap (
    LogID BIGINT IDENTITY(1,1) PRIMARY KEY,
    IP_Address VARCHAR(45) NOT NULL, -- Hỗ trợ cả IPv4 và IPv6
    ThoiGian DATETIME2 DEFAULT SYSDATETIME(), -- Lấy chính xác đến mili-giây cho AI tính toán
    HanhDong NVARCHAR(255) NOT NULL, -- VD: Login_Failed, View_Movie_1, Book_Ticket
    UserAgent NVARCHAR(500), -- Trình duyệt/Thiết bị
    TrangThai_CanhBao NVARCHAR(100) DEFAULT 'Normal' -- Normal / Suspicious / Blocked
);
GO