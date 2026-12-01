// Dữ liệu chuyến đi Hà Giang 3N2Đ (tour xe máy Epic): Hà Giang – Lô Lô Chải – Đồng Văn
// Tọa độ lấy từ OpenStreetMap; điểm có approx:true là vị trí gần đúng.
// Ảnh: Wikimedia Commons (giấy phép tự do), tên file + tác giả + giấy phép ở PHOTOS.

window.TRIP = {
  days: {
    0: 'Đêm 0 · Hà Nội → Hà Giang',
    1: 'Ngày 1 · TP Hà Giang → Lô Lô Chải',
    2: 'Ngày 2 · Lô Lô Chải → Đồng Văn',
    3: 'Ngày 3 · Đồng Văn → Mèo Vạc → TP Hà Giang'
  },
  cats: {
    stay:  { name: 'Nơi ở',     color: '#d23a2c' },
    sight: { name: 'Tham quan', color: '#1f7a55' },
    food:  { name: 'Quán ăn',   color: '#c2741a' },
    cafe:  { name: 'Cà phê',    color: '#6b4a2b' }
  }
};

window.PHOTOS = {"km0":{"f":"Hà Giang City.jpg","a":"Idan Robbins","l":"CC BY-SA 4.0"},"bacsum":{"f":"Dốc Bắc Sum (46762031595).jpg","a":"Sketyl","l":"CC BY 2.0"},"congtroi":{"f":"DuonglencongtroiQuanBa.jpg","a":"Thái Nhi","l":"Public domain"},"tamson":{"f":"Thị trấn Tam Sơn - NKS.jpg","a":"NKSTTSSHNVN","l":"CC BY-SA 4.0"},"quanba":{"f":"Quan Ba Hagiang.JPG","a":"Nguyen Thien Tao","l":"CC BY-SA 3.0"},"canty":{"f":"Cán Tỷ, Quản Bạ, Hà Giang, Vietnam - panoramio.jpg","a":"trungydang","l":"CC BY 3.0"},"yenminh":{"f":"Autumn comes on TerraceField-YenMinh HaGiang Vietnam.jpg","a":"BacLuong","l":"Public domain"},"thamma":{"f":"Tham Ma pass - Dong Van.jpg","a":"NKSTTSSHNVN","l":"CC BY-SA 4.0"},"phocao":{"f":"Center PhoCao-DongVan@HaGiang-2006.jpg","a":"BacLuong","l":"Public domain"},"pao":{"f":"Nhà trình tường ở Lũng Cẩm - NKS.jpg","a":"NKSTTSSHNVN","l":"CC BY-SA 4.0"},"sungla":{"f":"Sủng Là, Đồng Văn, Hà Giang, Vietnam - panoramio.jpg","a":"trungydang","l":"CC BY 3.0"},"lungcu":{"f":"Lung Cu flag tower of Ha Giang in 2014 01.jpg","a":"Vuong Tri Binh","l":"CC BY-SA 4.0"},"lungcu2":{"f":"Lá cờ Việt Nam trên đỉnh Cột cờ Lũng Cú.JPG","a":"Leminhel","l":"Public domain"},"lolo":{"f":"Lô Lô Chải 2022 - NKS.jpg","a":"NKSTTSSHNVN","l":"CC BY-SA 4.0"},"dongvan":{"f":"Dong Van old town.jpg","a":"HuangWending18072009","l":"CC0"},"dongvan2":{"f":"Đồng Văn, Vietnam - 5.jpg","a":"Benjamin Smith","l":"CC BY-SA 4.0"},"cho":{"f":"Covered market of Dong Van in 2014.jpg","a":"Vuong Tri Binh","l":"CC BY-SA 4.0"},"phocoffee":{"f":"Pho Co Coffee in Dong Van.jpg","a":"Vuong Tri Binh","l":"CC BY-SA 4.0"},"phocoffee2":{"f":"Cà phê phố cổ.jpg","a":"Khoitran1957","l":"CC BY-SA 4.0"},"pho":{"f":"Dong Van-style chicken pho.jpg","a":"Vuong Tri Binh","l":"CC BY-SA 4.0"},"mapileng":{"f":"Mã Pí Lèng Pass, Vietnam.jpg","a":"Hoach Le Dinh","l":"CC0"},"mapileng2":{"f":"Đèo Mã Pí Lèng 2022.jpg","a":"NKSTTSSHNVN","l":"CC BY-SA 4.0"},"nhoque":{"f":"Sông Nho Quế 2022 - NKS.jpg","a":"NKSTTSSHNVN","l":"CC BY-SA 4.0"},"meovac":{"f":"Thị trấn Mèo Vạc.jpg","a":"Khoitran1957","l":"CC BY-SA 4.0"},"meovaccho":{"f":"Mèo Vạc market - 05.jpg","a":"Benjamin Smith","l":"CC BY-SA 4.0"},"road":{"f":"Road in Hà Giang province.jpg","a":"Benjamin Smith","l":"CC BY-SA 4.0"}};

// [id, tên, loại, ngày, lat, lng, mô tả, mẹo, [ảnh], approx?]
window.PLACES = [
 // ---- Nơi ở ----
 ['hostel','Hostel TP Hà Giang (tour xếp)','stay',0,22.8265,104.9875,'Giường dorm nghỉ tạm 3h–7h sáng sau chuyến xe cabin đêm từ Hà Nội. 7h30 gặp HDV và xuất phát.','Tên hostel do tour Epic xếp, hỏi HDV. Muốn phòng riêng: phụ phí 300k/phòng 2 người.',['km0'],true],
 ['lolo-homestay','Lolo Village Homestay','stay',1,23.3640,105.3108,'Đêm 1. Homestay nhà trình tường ngay lối vào bản Lô Lô Chải, nhìn thẳng lên cột cờ Lũng Cú và ruộng bậc thang.','Tối có lẩu gà đen (tour bao). Sáng dậy sớm đi dạo bản lúc sương còn phủ.',['lolo'],true],
 ['epic-dongvan','Epic Đồng Văn Hotel','stay',2,23.2785,105.3590,'Đêm 2. Khách sạn 3 sao ở trung tâm thị trấn Đồng Văn, cách phố cổ khoảng 200 m, phòng đón nắng sớm.','Tối đi bộ ra phố cổ, không cần xe.',['dongvan2'],true],

 // ---- Ngày 1 ----
 ['km0','Cột mốc Km0 Hà Giang','sight',1,22.8273,104.9842,'Điểm bắt đầu và kết thúc cung đường QL4C. Check-in mở màn hành trình (và chốt hành trình ngày 3).','Sáng sớm vắng, chụp ảnh đẹp hơn.',['km0','road']],
 ['phochua','Phở chua Hiền Lương','food',1,22.8245,104.9860,'Phở chua đặc sản Hà Giang, khoảng 25–40k/tô. Tour cho ăn sáng bún vịt / phở bò tráng tay / phở chua lúc 8h30.','Nguồn ghi 2 địa chỉ (12 Bạch Đằng / 543 Nguyễn Trãi), mở Google Maps kiểm tra.',[],true],
 ['bacsum','Dốc Bắc Sum','sight',1,22.9882,104.9359,'Con dốc uốn nhiều tầng đầu tiên trên QL4C, nhìn xuống thung lũng ruộng ngô.','Dốc dài, đi số thấp, nhường xe tải.',['bacsum']],
 ['congtroi','Cổng trời Quản Bạ','sight',1,23.0493,104.9930,'Đèo cao khoảng 1.500 m, điểm dừng ngắm toàn cảnh thung lũng Tam Sơn.','Hay có sương mù buổi sáng, mặc thêm áo gió.',['congtroi','quanba']],
 ['nuidoi','Núi đôi Cô Tiên','sight',1,23.0700,104.9990,'Hai quả núi tròn cân đối giữa thung lũng Tam Sơn, gắn với truyền thuyết nàng tiên.','Đẹp nhất mùa lúa chín (tháng 9–10) và mùa tam giác mạch.',['tamson'],true],
 ['canty','Cây cô đơn – dốc Cán Tỷ','sight',1,23.1200,105.0300,'Cây nghiến cổ thụ đứng chênh vênh trên vách đá, trên cung đường mới Quản Bạ – Yên Minh (gần trường mầm non Lao Chải).','Vị trí gần đúng: hỏi HDV, tour có dừng check-in trước bữa trưa.',['canty'],true],
 ['phongvan','Phong Vân Quán (Yên Minh)','food',1,23.1177,105.1443,'Quán lớn nhất thị trấn Yên Minh, hai tầng, cơm món nhiều thịt nhiều rau. Tour ăn trưa ở Yên Minh khoảng 12h15.','233 Tổ 5, TT Yên Minh.',['yenminh']],
 ['thamma','Dốc Thẩm Mã','sight',1,23.1689,105.1941,'Con dốc chữ chi nổi tiếng, trên đỉnh có trẻ em mang giỏ hoa chụp ảnh cùng khách.','Muốn chụp với các em thì hỏi trước, gửi chút tiền.',['thamma']],
 ['cafe-tgm','Cà phê Tam Giác Mạch (Thẩm Mã)','cafe',1,23.1694,105.1944,'Quán ngay đỉnh dốc Thẩm Mã, ngồi nhìn xuống con dốc uốn lượn.','Dừng uống nước, nghỉ chân sau đoạn đèo.',[]],
 ['phocao','Phố Cáo','sight',1,23.2008,105.1759,'Thung lũng đá với bản làng người Mông, chợ phiên họp theo chu kỳ.','Trùng ngày chợ phiên thì ghé xem.',['phocao']],
 ['chinkhoanh','Dốc Chín Khoanh','sight',1,23.2099,105.1952,'Con dốc 9 khúc cua uốn quanh núi, điểm ngắm có lan can.','Chụp từ trên đỉnh dốc nhìn xuống.',[]],
 ['pao','Nhà của Pao (Lũng Cẩm)','sight',1,23.2271,105.2024,'Bối cảnh phim "Chuyện của Pao", nhà trình tường người Mông cổ giữa thung lũng Lũng Cẩm.','Có thu vé nhỏ (tour bao vé).',['pao']],
 ['sungla','Thung lũng Sủng Là','sight',1,23.2326,105.2163,'Thung lũng hoa: tam giác mạch, cải vàng vào thu – đông.','Mùa tam giác mạch tháng 10–12.',['sungla']],
 ['vuong','Dinh thự họ Vương','sight',1,23.2562,105.2621,'Dinh "vua Mèo" Vương Chính Đức xây cuối thế kỷ 19, di tích quốc gia đặc biệt, kiến trúc Mông – Hán – Pháp.','Tham quan khoảng 45–60 phút.',[]],
 ['lungcu','Cột cờ Lũng Cú','sight',1,23.3635,105.3163,'Cột cờ nơi địa đầu Tổ quốc trên đỉnh núi Rồng, leo khoảng 400 bậc. Tour đến lúc 16h30.','Mang CCCD. Gió lớn, mặc ấm.',['lungcu','lungcu2']],
 ['lolo','Làng Lô Lô Chải','sight',1,23.3642,105.3101,'Làng cổ của người Lô Lô dưới chân cột cờ, nhà trình tường, được UN Tourism chọn là Làng du lịch tốt nhất thế giới.','Sáng sớm và cuối chiều là lúc đẹp nhất.',['lolo']],
 ['cucbac','Cafe Cực Bắc','cafe',1,23.3644,105.3095,'Quán nhà trình tường trong bản Lô Lô Chải, ngồi ngắm cột cờ Lũng Cú. Có cho thuê trang phục Lô Lô chụp ảnh.','Chỉ 4–5 bàn ngoài sân, đến sớm.',[]],

 // ---- Ngày 2 ----
 ['phoco','Phố cổ Đồng Văn','sight',2,23.2797,105.3608,'Dãy nhà cổ trình tường, mái ngói âm dương dựa lưng núi. Buổi tối lên đèn, nhiều quán xá.','Đi bộ lúc 7h sáng hoặc sau 19h30.',['dongvan','dongvan2']],
 ['cho','Chợ phiên Đồng Văn','sight',2,23.2769,105.3610,'Chợ phiên vùng cao họp sáng Chủ nhật: người Mông, Lô Lô, Dao xuống chợ.','Chỉ có sáng Chủ nhật, đến trước 9h.',['cho']],
 ['phocoffee','Cà phê Phố Cổ','cafe',2,23.2794,105.3613,'Quán trong ngôi nhà cổ hơn 100 tuổi ở góc chợ, được coi là đẹp nhất Đồng Văn. Tour có "ly cafe ấm" ở phố cổ buổi sáng.','Ngồi tầng trên nhìn ra quảng trường chợ.',['phocoffee','phocoffee2']],
 ['thienhuong','Làng cổ Thiên Hương','sight',2,23.3084,105.3624,'Làng cổ nhà trình tường gần Đồng Văn, tour ghé kèm Đèo Gió lúc 9h30.','Đường làng hẹp, đi chậm.',[],true],
 ['bothaoduoc','Bò Thảo Dược (Đồng Văn)','food',2,23.2788,105.3615,'Bò nướng đá, các món bò ướp thảo dược ở khu chợ cổ. Tour ăn trưa và tối ở nhà hàng Phùng Thanh (chưa tìm được trên mạng, hỏi HDV).','Gợi ý cho bữa tự túc.',['pho']],
 ['vegan','Good Vibes – the 27 club (chay)','food',2,23.2773,105.3603,'Quán chay ở Đồng Văn, khi muốn đổi bữa nhẹ bụng.','',[]],
 ['mapileng','Đèo Mã Pì Lèng','sight',2,23.2420,105.3979,'Một trong "tứ đại đỉnh đèo" Việt Nam, nhìn xuống hẻm Tu Sản và dòng Nho Quế xanh ngọc.','Buổi chiều nắng xiên, ảnh đẹp nhất.',['mapileng','mapileng2']],
 ['hanhphuc','Con đường Hạnh Phúc – điểm ngắm','sight',2,23.2406,105.4121,'Điểm ngắm trên con đường do hàng vạn thanh niên xung phong mở bằng tay những năm 1959–1965.','',['road']],
 ['dvbar','Dong Van Bar Coffee & Snacks','cafe',2,23.2304,105.4141,'Quán nhỏ trên đèo, view nhìn thẳng xuống sông Nho Quế.','Dừng nghỉ trước khi xuống bến thuyền.',[]],
 ['nhoque','Sông Nho Quế – Hẻm Tu Sản','sight',2,23.2309,105.4266,'Du thuyền trên dòng nước xanh ngọc giữa hẻm vực sâu 700–800 m.','Đường xuống bến khá dốc, mang giày bám.',['nhoque']],
 ['tusan-food','Nhà ăn Bến thuyền Tu Sản','food',2,23.2309,105.4266,'Quán ăn ngay khu bến thuyền, tiện nghỉ chân sau khi đi thuyền.','',[]],
 ['banhcuon','Bánh cuốn Bà Hà (sáng ngày 3)','food',3,23.2790,105.3612,'Bánh cuốn nước xương kiểu Đồng Văn, 31 Phố Cổ. Ăn kèm xôi ngũ sắc, thắng dền.','Ăn sáng 7h30 trước khi rời Đồng Văn.',['pho'],true],

 // ---- Ngày 3 ----
 ['meovac','Thị trấn Mèo Vạc','sight',3,23.1644,105.4088,'Thị trấn phía Đông, chợ trung tâm và chợ đêm. Tour ghé làng văn hoá H\'Mông.','Chợ phiên Mèo Vạc họp sáng Chủ nhật.',['meovac','meovaccho']],
 ['mais','Mai\'s House Restaurant (Mèo Vạc)','food',3,23.1617,105.4124,'Nhà hàng ở thị trấn Mèo Vạc, tiện ghé uống nước, ăn nhẹ.','',[]],
 ['chum','Dốc chữ M (Mậu Duệ)','sight',3,23.0700,105.2350,'Cung đường uốn hình chữ M nhìn từ trên cao ở Mậu Duệ, điểm check-in ngày 3.','Vị trí gần đúng: HDV sẽ dừng đúng điểm ngắm.',[],true],
 ['quanba-lunch','Ăn trưa Quản Bạ (Tam Sơn)','food',3,23.0651,104.9923,'Tour ăn trưa 12h ở Quản Bạ với món đặc trưng vùng (thắng cố, cháo ấu tẩu, rau rừng).','',['quanba'],true],
 ['nuicam','Cafe Núi Cấm','cafe',3,22.8240,104.9782,'Quán trên núi Cấm nhìn toàn cảnh TP Hà Giang, mở 7h–23h30. Hợp để ngồi trước giờ xe về Hà Nội lúc 16h.','Cách trung tâm 10–15 phút, cuối tuần đông.',['km0'],true]
];

// Cung đường đi gần đúng theo lịch trình
window.ROUTE = {
  1: [[22.8273,104.9842],[22.9882,104.9359],[23.0493,104.993],[23.07,104.999],[23.12,105.03],[23.1177,105.1443],[23.1689,105.1941],[23.2008,105.1759],[23.2099,105.1952],[23.2271,105.2024],[23.2562,105.2621],[23.2797,105.3608],[23.33,105.34],[23.3635,105.3163]],
  2: [[23.3642,105.3101],[23.33,105.34],[23.3084,105.3624],[23.2797,105.3608],[23.242,105.3979],[23.2406,105.4121],[23.2309,105.4266],[23.242,105.3979],[23.2797,105.3608]],
  3: [[23.2797,105.3608],[23.242,105.3979],[23.1644,105.4088],[23.07,105.235],[23.1177,105.1443],[23.0651,104.9923],[22.9882,104.9359],[22.8273,104.9842]]
};
