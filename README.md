# Hà Giang 3N2Đ – bản đồ chuyến đi

App web (PWA) cài được lên điện thoại, cho chuyến tour xe máy Hà Giang – Lô Lô Chải – Đồng Văn.

- 37 địa điểm theo lịch trình: nơi ở, điểm tham quan, quán ăn, cà phê; lọc theo ngày và loại
- GPS: sắp xếp địa điểm gần → xa, hiện khoảng cách và hướng (chạy cả khi mất sóng)
- Tuyến đường từng ngày vẽ trên bản đồ
- 26 ảnh từ Wikimedia Commons, ghi tên tác giả và giấy phép
- Nút **⬇ Offline**: tải bản đồ dọc tuyến và ảnh về máy (khoảng 10 MB) để dùng khi không có mạng
- Nút **Chỉ đường**: mở Google Maps khi có mạng

## Cài lên Android

1. Mở link GitHub Pages bằng Chrome.
2. Bấm ⋮ → **Thêm vào màn hình chính**.
3. Lúc có wifi, mở app → bấm **⬇ Offline** → **Bắt đầu tải**.

## Dữ liệu

- Địa điểm sửa trong `data.js`. Tọa độ lấy từ OpenStreetMap; điểm đánh dấu viền đứt là vị trí gần đúng.
- Bản đồ © OpenStreetMap contributors. Thư viện bản đồ [Leaflet](https://leafletjs.com) (giấy phép BSD-2, xem `vendor/LEAFLET-LICENSE`).
- Thông tin quán ăn, cà phê tổng hợp từ Foody, Mia.vn, Vietnam Coracle, báo Tiền Phong; có thể đã thay đổi.

## App Android (Flutter) – thư mục `app/`

Bản app native, bản đồ vector nhãn tiếng Việt (OpenFreeMap), tải offline cả vùng.

- Tải bản mới nhất: https://github.com/dgvtanh/hagiang-map/releases/latest/download/DuLich.apk
- Mỗi lần đẩy code trong `app/` lên `main`, GitHub Actions tự build APK và đăng lên Releases.
- Dữ liệu chuyến đi: `app/assets/trips/*.json` (mỗi chuyến/tỉnh một file, khai báo trong `index.json`).
- Kiểu bản đồ: `map/style-vi.json` (phục vụ qua GitHub Pages, sửa không cần build lại app).
- Khoá `app/android/app/sideload.jks` chỉ dùng cho bản tự cài; lên CH Play thì dùng khoá riêng giữ kín.
