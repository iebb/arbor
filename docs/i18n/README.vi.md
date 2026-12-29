<div align="center">

# Arbor

**Trải nghiệm File Explorer của Windows, được xây dựng nguyên bản cho macOS.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · **Tiếng Việt** · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Cắt & Dán thực sự (`⌘X` / `⌘V`) · `Enter` để mở · `F2` để đổi tên · Thanh địa chỉ nhập trực tiếp · Trình quản lý 7z/ZIP/TAR tích hợp · Chế độ Ngăn kép · Thùng rác & Thẻ Finder · 20 ngôn ngữ · Tốc độ AppKit nguyên bản

<br/>

**[Tải bản phát hành mới nhất](https://github.com/iebb/arbor/releases/latest)** · **[Trang web](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[Bản beta công khai trên TestFlight](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Chế độ xem Chi tiết của Arbor cùng Ngăn chi tiết](../screenshots/details-en.png)

</div>

---

## Vì sao chọn Arbor?

Chuyển từ Windows sang macOS thường đồng nghĩa với việc phải học lại những thói quen quản lý tệp đã hình thành qua hàng chục năm. **Arbor** mang toàn bộ quy trình làm việc của File Explorer trên Windows 11 lên Mac — được viết từ đầu bằng **Swift và AppKit** (không Electron, không web view) để luôn nhanh, nhẹ và nguyên bản, hỗ trợ tab macOS, Quick Look, kéo và thả với Finder và Chế độ tối.

- **Thói quen quen thuộc:** `⌘X` / `⌘V` thực sự cắt và di chuyển tệp (mục đã cắt được làm mờ, nhấn `Esc` để hủy), `Enter` để mở, `F2` để đổi tên (chỉ chọn phần tên chính) và `Backspace` để quay lại.
- **Bố cục Explorer đầy đủ:** Cây thư mục bên trái, thanh đường dẫn có thể nhấp với khả năng nhập đường dẫn trực tiếp và chạy `cmd`/`zsh`, thanh menu trong cửa sổ (tùy chọn), chế độ Ngăn kép (`⌥⌘2`), 8 bố cục biểu tượng/danh sách/chi tiết/nội dung, nhóm có thể thu gọn, Ngăn xem trước và Ngăn chi tiết, cùng thanh trạng thái.
- **Tệp lưu trữ & công cụ mạnh mẽ tích hợp sẵn:** Nén và giải nén `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz` và `.tar` bằng hộp thoại **Thêm vào tệp lưu trữ** theo phong cách 7-Zip, nhấp đúp vào tệp lưu trữ để duyệt bên trong như thư mục, menu **Mới ▸** linh hoạt và hộp thoại **Thuộc tính** nhiều tab (tên tệp có thể chỉnh sửa, EXIF, mã kiểm tra SHA-256/MD5, quyền POSIX).
- **20 ngôn ngữ:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska và العربية — có thể chuyển đổi trong Cài đặt, với cách dùng từ chuẩn của File Explorer trên Windows 11.

---

## Ảnh chụp màn hình

| Biểu tượng lớn & Ngăn chi tiết (Chế độ tối) | Tùy chọn thư mục (Cài đặt) |
| :---: | :---: |
| ![Ảnh trong Arbor ở Chế độ tối](../screenshots/photos-dark-en.png) | ![Tùy chọn thư mục của Arbor](../screenshots/settings-en.png) |

| Nhóm có thể thu gọn | Hộp thoại Thuộc tính |
| :---: | :---: |
| ![Nhóm có thể thu gọn trong Arbor](../screenshots/grouped-en.png) | ![Thuộc tính trong Arbor](../screenshots/properties-en.png) |

<div align="center">

![Chế độ xem Máy Mac này của Arbor](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Ảnh chụp màn hình tiếng Trung giản thể</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Tính năng

### Cửa sổ & Điều hướng
- **Tab macOS nguyên bản & chế độ Ngăn kép** — `⌘T`, nút `+` trên thanh tab, `⇧⌘T` Mở lại tab đã đóng, Nhân đôi tab, Đóng các tab khác hoặc **nhấp chuột giữa** vào bất kỳ thư mục nào; bạn có thể tắt tab trong Cài đặt nếu thích cửa sổ một thư mục. Chia đôi bất kỳ cửa sổ nào bằng `⌥⌘2` (`F6` chuyển tiêu điểm), hoặc bật **thanh menu trong cửa sổ** kiểu cổ điển (tùy chọn) bên dưới thanh tiêu đề.
- **Thanh địa chỉ dạng đường dẫn, nhập trực tiếp** — Các nút Quay lại, Chuyển tiếp, Lên và Làm mới; các đoạn đường dẫn có thể nhấp kèm menu thả xuống thư mục con; menu tràn `«` tự động; nhấp chuột phải vào Quay lại/Chuyển tiếp để xem lịch sử. Nhấp vào khoảng trống (hoặc nhấn `⌘L` / `⌥D` / `F4`) để nhập đường dẫn với tính năng tự hoàn thành tên thư mục (`~`, đường dẫn tương đối, đường dẫn trong dấu ngoặc kép, `This Mac`, `Trash`, `\\server\share`, `smb://…`) hoặc chạy `cmd` / `zsh` để mở Terminal tại thư mục hiện tại.
- **Tìm kiếm & bộ lọc dựa trên Spotlight** — Tìm trong thư mục hiện tại và các thư mục con ngay khi bạn gõ bằng Spotlight (`MDQuery`), tự động chuyển sang quét hệ thống tệp đối với ổ đĩa chưa được lập chỉ mục, mục ẩn và tệp lưu trữ ZIP. Hỗ trợ ký tự đại diện (`*.pdf`, `IMG_????.jpg`) và cú pháp bộ lọc (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Ngăn dẫn hướng & Thùng rác** — Thư mục chính, iCloud Drive, các thư mục Truy cập nhanh đã ghim, thư mục thường dùng, Máy Mac này › ổ đĩa › thư mục và **Thùng rác** (duyệt các mục đã xóa, **Đặt lại** về thư mục gốc, kéo và thả vào thùng rác và **Dọn sạch Thùng rác…**).
- **Thanh lệnh & thanh trạng thái** — `Mới ▾` · Cắt · Sao chép · Dán · Đổi tên · Chia sẻ · Xóa · `Sắp xếp ▾` · `Xem ▾` · `⋯` · Xem trước · Chi tiết, cùng số mục theo thời gian thực, số lượng/kích thước mục đã chọn và nút chuyển nhanh Chi tiết / Biểu tượng lớn.

### Chế độ xem & Ngăn
- **Đủ 8 bố cục của Explorer** (`⌃⇧1`…`8`, thu phóng mượt mà bằng `⌘+` / `⌘−`) — Biểu tượng rất lớn, lớn, trung bình và nhỏ, Danh sách, **Chi tiết**, Ô xếp và **Nội dung**. Mỗi thư mục ghi nhớ bố cục, thứ tự sắp xếp và cách nhóm riêng.
- **Chế độ xem Chi tiết & thao tác trên khoảng trống** — Tên (kèm **chấm màu Thẻ Finder** nguyên bản), Ngày sửa đổi, Loại, Kích thước (tính bằng KB, như Explorer), Thẻ, Ngày tạo và Thư mục (trong kết quả tìm kiếm). Sắp xếp tự nhiên (`file2` đứng trước `file10`), thư mục được xếp trước, ẩn/hiện cột, kéo để sắp xếp lại cột và *Tự động điều chỉnh kích thước tất cả các cột*. Nhấp, nhấp chuột phải hoặc kéo khung chọn ở vùng sau cột cuối cùng được xem như thao tác trên khoảng trống của thư mục, giống hệt Windows Explorer.
- **Nhóm có thể thu gọn** — Nhóm theo Tên, Ngày sửa đổi (*Hôm nay*, *Hôm qua*, *Tuần trước*…), Loại hoặc Kích thước (*Rất nhỏ*, *Nhỏ*, *Trung bình*…). Nhấp vào tiêu đề nhóm bất kỳ để thu gọn/mở rộng, hoặc nhấp chuột phải để thu gọn/mở rộng tất cả.
- **Ngăn xem trước (`⌥P`) & Ngăn chi tiết (`⌥⇧P`)** — Ngăn xem trước bằng Quick Look, hoặc Ngăn chi tiết kiểu Windows 11 hiển thị hình thu nhỏ cỡ lớn, loại tệp, kích thước chính xác theo byte, kích thước và số mục của thư mục theo thời gian thực, thẻ Finder, kích thước ảnh/video, thời lượng âm thanh/video, số trang PDF, ngày tháng và vị trí.
- **Máy Mac này** — Tổng quan nhanh về các thư mục người dùng, ổ đĩa đã gắn với thanh dung lượng bo tròn, vị trí mạng đã ánh xạ và Mục ưa thích.

### Thao tác tệp & Tệp lưu trữ
- **Cắt, Sao chép & Dán thực sự** — Hoạt động cùng Finder qua bảng nhớ tạm của hệ thống; mục đã cắt được làm mờ cho đến khi dán (nhấn `Esc` để hủy). Hỗ trợ **Dán bí danh** và đặt tên kiểu `name - Copy.ext` khi dán tại chỗ.
- **Xử lý xung đột thông minh & hợp nhất thư mục** — Thay thế, Bỏ qua hoặc Giữ cả hai, kèm *Thực hiện cho tất cả các mục hiện tại*. Có thể hợp nhất các thư mục đã tồn tại (chỉ hỏi một lần ở cấp trên cùng; các thư mục lồng nhau được hợp nhất âm thầm và chỉ hỏi khi có tệp trùng).
- **Kéo và thả** — Cùng ổ đĩa thì di chuyển, khác ổ đĩa thì sao chép; giữ `⌥` để sao chép hoặc `⌘` để di chuyển. Hoạt động trong Arbor, giữa các tab/ngăn, khi thả vào Thùng rác ở thanh bên và với Finder.
- **Dịch vụ từ các ứng dụng đã cài** — Menu chuột phải có menu con **Dịch vụ ▸** chứa các Dịch vụ tệp và Tác vụ nhanh Automator mà ứng dụng đã cài và quy trình của riêng bạn cung cấp cho mục đang chọn (công cụ so sánh, terminal, trình nén…), bao gồm cả những dịch vụ Apple chỉ cho phép trong Finder, vì Arbor đóng vai trò thay thế Finder. Các dịch vụ đã tắt trong Cài đặt hệ thống › Bàn phím › Phím tắt bàn phím › Dịch vụ sẽ được ẩn, còn dịch vụ mới cài sẽ xuất hiện trong vòng 30 giây. Tiện ích mở rộng Finder (như menu Dropbox hay OneDrive) chỉ chạy bên trong Finder nên không thể xuất hiện. Chọn bố cục menu trong Tùy chọn thư mục › Xem: menu đầy đủ với Dịch vụ được nhóm lại (mặc định), menu đầy đủ với từng Dịch vụ được liệt kê riêng, hoặc menu rút gọn của Windows 11 với **Hiện thêm tùy chọn**. Nhấp chuột phải kèm `⌥` hoặc `⇧F10` luôn mở menu đầy đủ.
- **Đổi tên tại chỗ & hàng loạt** — `F2` hoặc nhấp lần thứ hai chậm sẽ chỉ chọn phần tên chính. Chọn nhiều mục rồi đổi tên một mục để tạo `Holiday (1).jpg`, `Holiday (2).jpg`… Cảnh báo trước khi thay đổi phần mở rộng đang hiển thị.
- **Menu `Mới ▸` thông minh** — Các mẫu Văn bản, Markdown, Văn bản có định dạng, Tập lệnh Shell và Tệp lưu trữ ZIP luôn có sẵn, cùng các mẫu Word, Excel, PowerPoint, LibreOffice và WPS được tự động phát hiện và chỉ hiển thị khi đã cài đặt, và mẫu tùy chỉnh của người dùng trong `~/Library/Application Support/Arbor/Templates/`.
- **Trình quản lý tệp lưu trữ 7z, ZIP & TAR tích hợp** — Nhấp đúp vào tệp lưu trữ `.zip`, `.7z`, `.tar.gz`, `.tar.bz2`, `.tar.xz` hoặc `.tar` để duyệt bên trong như thư mục, với Quick Look bằng phím Cách và giải nén từng mục. Nén bằng các định dạng nhanh hoặc hộp thoại **Thêm vào tệp lưu trữ…** kiểu 7-Zip (mức nén, LZMA2/PPMd, tệp lưu trữ liền khối, chia thành nhiều phần, loại trừ siêu dữ liệu và bảo vệ bằng mật khẩu — AES-256 khi đã cài 7-Zip).
- **Mở bằng cho tệp và thư mục** — Nhấp chuột phải vào bất kỳ tệp, thư mục, tổ hợp cả hai hoặc khoảng trống trong thư mục để dùng **Mở bằng ▸**. Menu liệt kê các ứng dụng báo với macOS rằng chúng có thể mở mọi mục đã chọn, với ứng dụng mặc định của macOS đứng đầu đối với tệp. **Chọn ứng dụng khác…** mở trình chọn liệt kê mọi ứng dụng đã cài theo các mục Đã ghim, Đề xuất và Ứng dụng khác, có kèm tìm kiếm. Ứng dụng bạn mở từ đó sẽ được ghim lên đầu menu Mở bằng cho loại tệp đó (thư mục có danh sách riêng) cho đến khi bạn bỏ ghim, và bất kỳ ứng dụng nào cũng có thể được ẩn khỏi danh sách. Với các tệp cùng một loại, trình chọn còn có thể đặt một ứng dụng làm mặc định của macOS (**Luôn dùng ứng dụng này để mở tệp .ext**) và **Bỏ mặc định** để quay về ứng dụng macOS đã dùng trước khi Arbor thay đổi. Thuộc tính hiển thị **Mở bằng … Thay đổi…**, mở cùng trình chọn đó. Arbor không có kiến thức dựng sẵn về bất kỳ ứng dụng nào, nên trình soạn thảo hay IDE mới cài sẽ xuất hiện ngay khi macOS nhận biết được nó.
- **Thẻ Finder & Thuộc tính nhiều tab** — Gán thẻ màu của macOS (`Red`…`Gray` hoặc thẻ tùy chỉnh) từ menu chuột phải **Thẻ ▸**, xem chấm màu trên mọi bố cục và lọc bằng `tag:` khi tìm kiếm. **Thuộc tính** (`⌥Return` / `⌘I`) có trường tên tệp có thể chỉnh sửa trải toàn chiều rộng, các tab **Chung**, **Chi tiết** (EXIF + mã kiểm tra SHA-256/MD5 theo yêu cầu) và **Quyền** POSIX cập nhật trực tiếp.
- **Xóa an toàn, Thùng rác & Hoàn tác/Làm lại đầy đủ** — `Delete` / `⌘⌫` chuyển vào Thùng rác; `⇧Delete` / `⌥⌘⌫` xóa vĩnh viễn sau khi xác nhận; `⇧⌘⌫` dọn sạch Thùng rác. `⌘Z` / `⇧⌘Z` trên toàn ứng dụng giúp hoàn tác và làm lại các thao tác sao chép, di chuyển, đổi tên, xóa, tạo thư mục/tệp mới và nén.

### Mạng, Phím tắt toàn cục & Tùy chọn thư mục
- **Thư mục chia sẻ qua mạng** — Kết nối tới máy chủ (`⌘K`) và Ánh xạ ổ đĩa mạng cho SMB, NFS, WebDAV và FTP (`\\server\share` hoặc `smb://server/share`), có tùy chọn kết nối lại khi khởi động.
- **Mở từ bất cứ đâu** — Phím tắt toàn cục tùy chọn (ví dụ `⌥⌘E`, giống `Win+E`) và *Mở Arbor khi đăng nhập*.
- **Tùy chọn thư mục (`⌘,`)** — Hộp thoại 3 tab của Explorer (*Chung*, *Xem*, *Tìm kiếm*) với OK / Hủy / Áp dụng và Khôi phục mặc định: vị trí khởi đầu, nhấp một lần để mở (gạch chân khi di chuột qua), hộp kiểm mục, chế độ xem thu gọn, ẩn phần mở rộng cho các loại tệp đã biết, tệp ẩn & tệp hệ điều hành được bảo vệ, khôi phục cửa sổ trước đó khi khởi động, hành vi phím Backspace, gõ để tìm kiếm và nhiều tùy chọn khác.
- **Nút cửa sổ kiểu Windows (tùy chọn)** — Tùy chọn thư mục › Xem có thể thay ba nút "đèn giao thông" bằng các nút Thu nhỏ, Phóng to / Khôi phục xuống và Đóng của Windows 11 ở bên phải thanh tiêu đề, với nút Đóng chuyển đỏ khi di chuột qua. Tắt theo mặc định.
- **Trang chào mừng khi mở lần đầu** — Một trang duy nhất để chọn nút cửa sổ kiểu Mac hoặc Windows, menu chuột phải đầy đủ hoặc ngắn, và có hiện phần mở rộng tệp hay không, cùng **Dùng Arbor thay cho Finder** và **Mở Arbor khi đăng nhập**. Mở lại qua Trợ giúp › **Hiện lại trang chào mừng**.
- **Dùng Arbor thay cho Finder** — Tùy chọn thư mục › Chung › **Đặt Arbor làm mặc định** chuyển các lệnh **Hiển thị trong Finder** và lệnh hiển thị tệp của ứng dụng khác (từ trình soạn thảo, mục tải xuống của trình duyệt, v.v.) sang Arbor, đồng thời yêu cầu macOS mở thư mục bằng Arbor. Các phiên bản macOS gần đây vẫn dùng Finder cho thư mục được mở từ Màn hình nền, Dock và một số ứng dụng, và hộp thoại sẽ cho biết thay đổi nào đã có hiệu lực. **Khôi phục Finder** để hoàn tác. (Không có trong phiên bản App Store.)

---

## Phím tắt

Phím tắt của Explorer hoạt động song song với phím tắt chuẩn của Mac (trên bàn phím Mac, phím Alt là `⌥`):

| Thao tác | Explorer | Mac |
| --- | --- | --- |
| Mở mục đã chọn | `Enter` | `⌘↓` |
| Mở thư mục trong tab mới | Nhấp chuột giữa | |
| Mở thư mục bằng ứng dụng được ghim đầu tiên (Mở bằng) | | Nhấp đúp kèm `⌥` |
| Quay lại / Chuyển tiếp | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Lên một cấp | `⌥↑` | `⌘↑` |
| Đổi tên | `F2` | |
| Cắt / Sao chép / Dán | | `⌘X` / `⌘C` / `⌘V` |
| Hủy thao tác Cắt đang chờ | `Esc` | `Esc` |
| Sao chép dưới dạng đường dẫn | | `⌥⌘C` |
| Hoàn tác / Làm lại | | `⌘Z` / `⇧⌘Z` |
| Xóa vào Thùng rác | `Delete (⌦)` | `⌘⌫` |
| Xóa vĩnh viễn | `⇧Delete` | `⌥⌘⌫` |
| Dọn sạch Thùng rác | | `⇧⌘⌫` |
| Thư mục mới / Tệp văn bản mới | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Sửa thanh địa chỉ | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Tìm kiếm | `F3` | `⌘F` |
| Làm mới | `F5` | `⌘R` |
| Thuộc tính | `⌥Enter` | `⌘I` |
| Menu chuột phải đầy đủ | `⇧F10` | Nhấp chuột phải kèm `⌥` |
| Ngăn xem trước | `⌥P` | `⌥⌘P` |
| Ngăn chi tiết | `⌥⇧P` | `⇧⌥⌘P` |
| Ngăn kép / chuyển tiêu điểm ngăn | `F6` | `⌥⌘2` |
| Quick Look | | `Space`, `⌘Y` |
| Chuyển bố cục (1…8) / thu phóng | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Kết nối tới máy chủ | | `⌘K` |
| Mục đầu tiên / cuối cùng | `Home` / `End` | |
| Tab mới / mở lại / nhân đôi / đóng tab | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Máy Mac này / Thư mục chính / Mục ẩn | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Các phiên bản

Arbor tạo hai phiên bản từ cùng một mã nguồn:

| | Tải trực tiếp (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Phân phối** | GitHub Releases (đã công chứng), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (miễn phí) · [Bản beta công khai trên TestFlight](https://testflight.apple.com/join/hhZMEqaN) |
| **Sandbox** | Không (dùng quyền thư mục chuẩn của macOS / Truy cập toàn bộ ổ đĩa) | Có (hỏi khi bạn mở một thư mục lần đầu và lưu quyền qua dấu trang có phạm vi bảo mật) |
| **Cập nhật** | Cập nhật tự động qua Sparkle | App Store |
| **Đặt làm trình xem thư mục mặc định** | Có | Không (giới hạn của sandbox) |

---

## Xây dựng từ mã nguồn

**Yêu cầu:** macOS 14+, Xcode 16+ và [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Khởi chạy tại một thư mục hoặc ngôn ngữ cụ thể:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Kiến trúc

```text
Arbor/
  App/            AppDelegate (windows, tabs, key monitor), MainMenu, BrowserWindowController
  Core/           Pure, unit-tested model: FileItem, Location, NavigationHistory, ViewSettings
                  & FileGrouping, NameGenerator, Format, PathResolver, Preferences
  Services/       DirectoryLoader, async DirectoryWatcher, Spotlight SearchService, VolumeService,
                  IconCache, ThumbnailProvider, FileClipboard, FileOperations, TransferPlanner,
                  NetworkLocations, GlobalHotKey, Distribution (Edition, SandboxAccess, Sparkle)
  UI/
    Browser/      BrowserViewController (+Commands, +Menus, +Delegates) — single command path
    AddressBar/   Breadcrumbs, path editing with autocomplete, search box
    CommandBar/   Command bar and status bar
    NavigationPane/ Lazy folder tree with auto-reveal and drag-and-drop
    Content/      ItemPresenter protocol, DetailsViewController, IconGridViewController (7 layouts),
                  ThisMacViewController, PreviewPaneController, DetailsPaneController
    Panels/       Properties, Folder Options, transfer progress
  Resources/      Assets, Info plists, 20 localizations (*.lproj)
ArborTests/       Unit tests for Core, Search, Grouping, Folder Merge, Network, and Clipboard
```

---

## Giấy phép

Arbor là phần mềm mã nguồn mở được phát hành theo [Giấy phép MIT](../../LICENSE).
