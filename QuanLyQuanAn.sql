create database QuanLyQuanAn
go
use QuanLyQuanAn
go

create table tblDanhMucMon
(
	iMadanhmuc int primary key not null,
	sTendanhmuc nvarchar(20)
)
create table tblMon
(
	iMamon int primary key not null,
	sTenmon nvarchar(50) not null,
	iMadanhmuc int not null,
	fDonGia float,
	CONSTRAINT FK_loaisp FOREIGN KEY(iMadanhmuc) REFERENCES tblDanhMucMon(iMadanhmuc)
)
alter table tblMon add sDonvitinh nvarchar(50)

create table tblTaiKhoan
(	
	sTendangnhap varchar(20) primary key not null,
	sMatkhau varchar(20),
	sChucvu nvarchar(20),
)


create table tblBan
(
	iMaban int primary key not null,
	sTrangthai nvarchar(20) ,   --Trống || Có người
)

create table tblHoaDon
(
	sMaHD varchar(20) primary key not null,
	iMaban int,
	sTendangnhap varchar(20),
	dThoigianvao datetime,
	dThoigianra datetime,
	fTongtien float,
	fKhuyenMai float,
	sTrangThaiHD nvarchar(50),
	foreign key(sTendangnhap) references tblTaiKhoan(sTendangnhap),
	foreign key(iMaban) references tblBan(iMaban),
)


Create TABLE tblChiTietHoaDon 
(
    sMaHD VARCHAR(20) NOT NULL,
    iMamon int NOT NULL,
    iSoluong INT NOT NULL CHECK (iSoluong > 0), 
    fGia float NOT NULL CHECK (fGia >= 0), 
    fThanhtien AS (iSoluong * fGia) PERSISTED,
    FOREIGN KEY (sMaHD) REFERENCES tblHoaDon(sMaHD),
	FOREIGN KEY (iMamon) REFERENCES tblMon(iMamon),
	PRIMARY KEY(sMaHD,iMamon)
);




--Nhập Dữ liệu
INSERT INTO tblDanhMucMon
VALUES(1,N'Đồ ăn'),
(2,N'Nước uống')

INSERT INTO tblMon
VALUES(1,N'Bò sốt tiêu đen',1,50000,N'Đĩa'),
(2,N'Hàu nướng phô mai',1,75000,N'Đĩa'),
(3,N'Sữa đậu nành',2,20000,N'Cốc'),
(4,N'Coca',2,15000,N'Lon'),
(5,N'Cơm tấm',1,35000,N'Đĩa'),
(6,N'Bia',2,25000,N'Lon'),
(7,N'Mỳ cay',1,45000,N'Đĩa'),
(8,N'Tôm hấp',1,200000,N'Kg'),
(9,N'Phở',1,35000,N'Bát'),
(10,N'Bê cháy tỏi',1,55000,N'Đĩa')

insert into tblTaiKhoan
values
('admin','admin',N'Admin'),
('phuc','123456',N'Nhân viên');


insert into tblBan
values(1,N'Trống'),
(2,N'Có người'),
(3,N'Trống'),
(4,N'Trống'),
(5,N'Trống'),
(6,N'Trống'),
(7,N'Có người'),
(8,N'Trống'),
(9,N'Có người'),
(10,N'Trống')

INSERT INTO tblHoaDon (sMaHD, iMaban, sTendangnhap, dThoigianvao, dThoigianra, fTongtien, fKhuyenMai, sTrangThaiHD)
VALUES 
('HD001', 1, 'admin', '2025-02-17 10:30:00', '2025-02-17 12:00:00', 500000, 0.1, 'Đã thanh toán'),
('HD002', 2, 'admin', '2025-02-17 14:15:00', '2025-02-17 15:45:00', 300000, 0, 'Chưa thanh toán'),
('HD003', 7, 'admin', '2025-02-17 08:00:00', '2025-02-17 09:30:00', 450000, 0, 'Đã thanh toán'),
('HD004', 9, 'admin', '2025-02-18 18:20:00', '2025-02-18 20:00:00', 700000, 0.1, 'Đã thanh toán'),
('HD005', 10, 'admin', '2025-02-18 20:10:00', '2025-02-18 21:40:00', 600000, 0.1, 'Chưa thanh toán');

INSERT INTO tblChiTietHoaDon(sMaHD,iMamon,iSoluong,fGia)
VALUES
('HD001',1,1,50000),
('HD001',2,1,75000),
('HD002',3,2,20000),
('HD002',9,2,35000),
('HD003',8,1,200000),
('HD004',5,1,35000),
('HD005',7,1,20000)


--View món
CREATE OR ALTER VIEW v_Mon
AS
	SELECT iMamon as [STT],sTenmon as [Tên món], sTendanhmuc as[Danh mục],fDonGia as [Đơn giá],sDonvitinh as [Đơn vị tính]
	from tblMon inner join tblDanhMucMon on tblMon.iMadanhmuc = tblDanhMucMon.iMadanhmuc


--View bàn
CREATE OR ALTER VIEW v_Ban
AS
	SELECT iMaban AS [STT Bàn],sTrangthai as [Trạng thái]
	FROM tblBan

--View hóa đơn
CREATE OR ALTER VIEW v_HoaDon
AS
	SELECT sMaHD AS [Mã HD],iMaban as [Bàn],dThoigianvao as [Thời gian vào],dThoigianra as [Thời gian ra],sTrangThaiHD as[Trạng thái],fKhuyenMai as [Khuyến mãi],fTongtien as [Tổng tiền]
	FROM tblHoaDon

--view tài khoản
CREATE OR ALTER VIEW v_TaiKhoan
AS 
	SELECT sTendangnhap as [Tên đăng nhập],sMatkhau as [Mật khẩu]
	from tblTaiKhoan


--Thủ tục thêm món
CREATE OR ALTER PROC sp_ThemMon
@mamon int, @tenmon nvarchar(50),@madanhmuc int,@dongia float,@donvitinh nvarchar(50)
AS
	IF EXISTs(SELECT * FROM tblMon WHERE iMamon = @mamon) OR exists(select* from tblMon where sTenmon = @tenmon)
		RAISERROR(N'Món này đã có trong danh mục',16,1,@mamon)
	ELSE
		INSERT INTO tblMon(iMamon,sTenmon,iMadanhmuc,fDonGia,sDonvitinh)
		VALUES(@mamon,@tenmon,@madanhmuc,@dongia,@donvitinh)
--sửa món
CREATE OR ALTER PROC sp_SuaMon
@mamon int,@tenmon nvarchar(50),@madanhmuc int ,@dongia float,@donvitinh nvarchar(50)
AS
	IF NOT EXISTS(SELECT * FROM tblMon WHERE iMamon = @mamon)
		RAISERROR(N'Món này chưa có trong danh mục',16,1,@mamon)
	ELSE
		UPDATE tblMon
		SET sTenmon = @tenmon,iMadanhmuc = @madanhmuc ,fDonGia = @dongia ,sDonvitinh = @donvitinh
		WHERE iMamon = @mamon

--xóa món
CREATE OR ALTER PROC sp_XoaMon
@mamon int
AS
	DELETE FROM tblMon
	WHERE iMamon = @mamon

--tím món theo món
CREATE OR ALTER PROC sp_timMonTheoTen
@tenmon nvarchar(50)
AS
	SELECT * FROM v_Mon WHERE [Tên món] LIKE '%' + @tenmon + '%'



CREATE OR ALTER PROC sp_timMonTheoGia
@gia1 float,@gia2 float
AS
	SELECT * FROM v_Mon
	WHERE [Đơn giá] >= @gia1 AND [Đơn giá] <= @gia2

CREATE PROCEDURE sp_timMonTheoTenVaGia
    @tenmon NVARCHAR(50),
    @gia1 FLOAT,
    @gia2 FLOAT
AS
BEGIN
    SELECT * FROM v_Mon 
    WHERE [Tên món] LIKE '%' + @tenmon + '%' 
    AND [Đơn giá] BETWEEN @gia1 AND @gia2;
END;

--Thủ tục cập nhật trạng thái Bàn
CREATE OR ALTER PROC sp_CapNhatTrangThaiBan
@maban int,@trangthai nvarchar(20)
AS
	IF NOT EXISTS(SELECT * FROM tblBan WHERE iMaban = @maban)
		RAISERROR(N'Bàn này chưa có trong danh mục',16,1,@maban)
	ELSE
		UPDATE tblBan
		SET sTrangthai = @trangthai
		WHERE iMaban = @maban

--Tìm bàn theo trạng thái
CREATE OR ALTER PROC sp_TimBanTheoTrangThai
@trangthai nvarchar(20)
AS
	if not exists (select * from tblBan where sTrangthai= @trangthai)
		RAISERROR(N'Trạng thái không hợp lệ',16,1)
	else
		SELECT * FROM tblBan WHERE sTrangthai = @trangthai

--hiện chi tiết HD theo mã
CREATE OR ALTER PROC sp_HienChiTietHDTheoMa
@sohd varchar(20)
AS
	SELECT sTenmon as [Tên món],iSoluong as [Số lượng],fGia as [Đơn giá],fThanhtien as [Thành tiền]
	FROM tblChiTietHoaDon inner join tblMon on tblChiTietHoaDon.iMamon = tblMon.iMamon
	WHERE sMaHD = @sohd

CREATE OR ALTER PROC sp_ThemChiTietHD
@mahd varchar(20),@mamon int,@soluong int,@gia float
AS
	IF EXISTS (SELECT * FROM tblChiTietHoaDon WHERE iMamon = @mamon and sMaHD = @mahd)
		UPDATE tblChiTietHoaDon
		SET iSoluong += @soluong
		WHERE iMamon = @mamon AND sMaHD = @mahd
	ELSE
		insert into tblChiTietHoaDon(sMaHD,iMamon,iSoluong,fGia)
		values(@mahd,@mamon,@soluong,@gia)

CREATE OR ALTER PROC sp_SuaChiTietHD
@mahd varchar(20),@mamon int,@soluong int,@gia float
AS
	UPDATE tblChiTietHoaDon
	SET iSoluong = @soluong
	WHERE sMaHD = @mahd AND iMamon = @mamon


CREATE OR ALTER PROC sp_XoaChiTietHD
@mahd varchar(20),@mamon int
as 
	delete from tblChiTietHoaDon
	where sMaHD = @mahd and iMamon = @mamon

--thêm hóa đơn
CREATE OR ALTER PROC sp_ThemHoaDon
@mahd varchar(20),@maban int,@thoigianvao datetime,@khuyenmai float,@trangthaihd nvarchar(50)
as 
	if exists(select * from tblHoaDon where sMaHD = @mahd)
		raiserror(N'Mã hóa đơn đã có trong hệ thống',16,1)
	else
		insert into tblHoaDon(sMaHD,iMaban,dThoigianvao,fKhuyenMai,sTrangThaiHD)
		values(@mahd,@maban,@thoigianvao,@khuyenmai,@trangthaihd)

--sửa hóa đơn
CREATE OR ALTER PROC sp_SuaHoaDon
@mahd varchar(20),@maban int,@thoigianra datetime,@khuyenmai float,@trangthaihd nvarchar(50)
as 
	if not exists(select * from tblHoaDon where sMaHD = @mahd)
		raiserror(N'Mã hóa đơn không tồn tại',16,1)
	else
		update tblHoaDon
		set dThoigianra = @thoigianra,fKhuyenMai = @khuyenmai,sTrangThaiHD = @trangthaihd
		where sMaHD = @mahd 

CREATE OR ALTER PROC sp_XoaHoaDon
@mahd varchar(20)
as 
	delete from tblHoaDon
	where sMaHD = @mahd
--Cập nhật tổng tiền hóa đơn sau khi thêm,sửa,xóa
CREATE OR ALTER PROC sp_CapNhatTongTienHoaDon
    @mahd varchar(20)
AS
BEGIN
    UPDATE tblHoaDon
    SET fTongtien = (
        SELECT COALESCE(SUM(fThanhtien), 0)
        FROM tblChiTietHoaDon
        WHERE sMaHD = @mahd
    )
    WHERE sMaHD = @mahd;
END;

CREATE OR ALTER PROCEDURE sp_InChiTietHD
    @sohd VARCHAR(20)
AS
BEGIN
    SELECT 
        hd.sMaHD AS MaHD,
        b.iMaban AS MaBan,
        hd.dThoigianra AS NgayXuat,
        m.sTenmon AS TenMon,
        ct.iSoluong AS SoLuong,
        ct.fGia AS DonGia,
        ct.fThanhtien AS ThanhTien,
        hd.fKhuyenMai AS KhuyenMai    
    FROM 
        tblHoaDon hd
        JOIN tblChiTietHoaDon ct ON hd.sMaHD = ct.sMaHD
        JOIN tblMon m ON ct.iMamon = m.iMamon
        JOIN tblBan b ON hd.iMaban = b.iMaban
    WHERE 
        hd.sMaHD = @sohd
END

CREATE OR ALTER PROCEDURE sp_ThongKeSoLuongDat
    @thang INT,
    @nam INT
AS
BEGIN
    SELECT 
        m.sTenmon AS TenMon,
        SUM(ct.iSoluong) AS TongSoLuong,
        SUM(ct.fThanhtien) AS ThanhTien
    FROM 
        tblChiTietHoaDon ct
    JOIN tblMon m ON ct.iMamon = m.iMamon
    JOIN tblHoaDon hd ON ct.sMaHD = hd.sMaHD
    WHERE 
        MONTH(hd.dThoigianra) = @thang AND YEAR(hd.dThoigianra) = @nam
    GROUP BY 
        m.sTenmon
    ORDER BY 
        SUM(ct.iSoluong) DESC
END

CREATE OR ALTER PROCEDURE sp_ThongKeDoanhThu
    @ngaytruoc DATE,
    @ngaysau DATE
AS
BEGIN
    SELECT 
        sMaHD AS [Mã HD],
        dThoigianvao AS [Thời gian vào],
        dThoigianra AS [Thời gian ra],
        fTongtien AS [Tổng tiền]
    FROM 
        tblHoaDon
    WHERE 
        dThoigianra IS NOT NULL
        AND dThoigianra BETWEEN @ngaytruoc AND @ngaysau
END
