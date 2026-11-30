# 20 — Mở rộng lên 10 doanh nghiệp

> Ngày thực hiện: 29/11/2026. Thay quyết định chỉ dùng 3 mã (ADR-29 và phạm vi 3 mã của ADR-32): dữ liệu chính thức nay gồm đủ 10 mã MVP — FPT, HPG, VNM và **MWG, PNJ, REE, GAS, DGC, VHC, GMD**. Cùng chuẩn đã dùng cho 3 mã đầu: mỗi số đầu vào được đối chiếu với báo cáo tài chính hợp nhất đã kiểm toán.

## 1. Kết quả

| Hạng mục | 3 mã (trước) | 10 mã (nay) |
|---|---:|---:|
| Bộ báo cáo (mã × năm 2022–2025) | 12 | 40 |
| Số liệu đầu vào đã đối chiếu | 132 | 440 |
| Hiệu chỉnh theo báo cáo kiểm toán | 9 | 14 |
| Chỉ số VALID (2023–2025) | 72 | 240 |
| Liên kết truy vết đầu vào | 171 | 570 |
| Phiên giá (giá gốc + điều chỉnh) | 2.991 | 9.970 |
| Số cổ phiếu theo quý | 39 | 130 |
| Vốn cổ phần, cổ phiếu quỹ, lợi ích CĐKKS | 36 | 120 |
| Giá trị thị trường/định giá kiểm tra độc lập | 273 | 910 |

Không thêm bảng. CSDL vẫn 30 bảng nghiệp vụ, 23 view + 2 materialized view, 6 package; có 2 migration mới (mục 5).

## 2. Nguồn và cách đọc báo cáo kiểm toán

- Với mỗi mã, dùng BCTC hợp nhất đã kiểm toán năm 2023 và năm 2025: cột năm nay cho 2023/2025, cột so sánh cho 2022/2024 (cùng quy ước với 3 mã đầu).
- Bản dùng là bản doanh nghiệp công bố, lưu trên Vietstock (`static2.vietstock.vn/data/HOSE/<năm>/BCTC/VN/NAM/<MÃ>_Baocaotaichinh_<năm>_Kiemtoan_Hopnhat.pdf`). Mỗi tệp đều được lưu SHA-256, URL và thời điểm tải.
- Kiểm toán viên:

| Mã | BCTC 2023 | BCTC 2025 |
|---|---|---|
| MWG | EY Việt Nam | EY Việt Nam |
| PNJ | KPMG | PwC |
| REE | EY Việt Nam | EY Việt Nam |
| GAS | PwC | Deloitte |
| DGC | PwC | UHY |
| VHC | PwC | PwC |
| GMD | A&C | A&C |

- Hầu hết tệp là **bản scan có chữ ký, không có lớp chữ**; REE có lớp chữ nhưng lỗi phông. Vì vậy số liệu được chép từ ảnh từng trang (bảng cân đối, kết quả kinh doanh, lưu chuyển tiền tệ), **trước khi** mở số của CafeF. Số liệu không lấy từ nhà cung cấp rồi "xác nhận".
- Mỗi báo cáo được tự kiểm bằng các đẳng thức trên chính báo cáo:
  - 270 = 440 = 300 + 400;
  - 10 = 01 − 02 và 20 = 10 − 11;
  - 60 = 61 + 62 (= 50 − 51 − 52 khi cần);
  - CFO bằng tổng các dòng 08…17 khi cần.

  Cả 28 cột số đều thỏa.
- Đơn vị VND, phạm vi hợp nhất và kỳ 01/01–31/12 đọc từ tiêu đề từng báo cáo. Ngày công bố vẫn là UNKNOWN, giống 3 mã đầu.

## 3. Đối chiếu với CafeF

303/308 số khớp tuyệt đối. Năm số khác được hiệu chỉnh theo báo cáo kiểm toán:

| Mã | Năm | Chỉ tiêu | CafeF | Báo cáo kiểm toán | Ghi chú |
|---|---|---|---:|---:|---|
| GAS | 2023 | CFO | 0 | 13.827.044.652.491 | Phần lưu chuyển tiền HĐKD của CafeF toàn số 0 |
| PNJ | 2025 | CFO | −18.890.403.841 | 18.890.403.841 | CafeF sai dấu; tổng dòng 08…17 ra số dương |
| VHC | 2022 | CFO | 1.199.143.983.525 | 1.604.103.861.003 | Lấy từ cột so sánh của BCTC 2023 |
| VHC | 2023 | LNST | 977.846.273.543 | 973.756.841.307 | Lệch 4.089.432.236; 50 − 51 − 52 và 61 + 62 đều khớp số kiểm toán |
| VHC | 2023 | LNST công ty mẹ | 923.280.465.201 | 919.191.032.965 | Cùng mức lệch |

84 số vốn của 7 mã mới (vốn cổ phần 411a/411, cổ phiếu quỹ 415, lợi ích CĐKKS 429) khớp CafeF hoàn toàn. PNJ năm 2022–2023 chỉ trình bày dòng 411; dòng 415/429 không có trên báo cáo thì ghi 0.

## 4. Giá ngày và số cổ phiếu

Đã tải lại cả 10 mã trong một lần chạy (29/11/2026) để giá điều chỉnh của mọi mã cùng một ngày chụp. Nguồn vẫn như cũ: VNDirect là nguồn chính, CafeF để đối chiếu, SSI để phân xử.

**Giá điều chỉnh: quy tắc mới.** Ở cả 10 mã, giá điều chỉnh của VNDirect và SSI khớp nhau ở mọi phiên (lệch tối đa 0,13%). Riêng CafeF điều chỉnh khác cho một số sự kiện doanh nghiệp:

| Mã | Số phiên lệch CafeF | Giai đoạn | Tỷ lệ VNDirect/CafeF |
|---|---:|---|---|
| MWG | 992 | 04/01/2022–31/12/2025 | 0,987–1,082 |
| DGC | 487 | 04/01/2022–18/12/2023 | ≈ 0,968 |
| GMD | 992 | 04/01/2022–31/12/2025 | 0,649–0,667 |

Quy tắc: giá điều chỉnh lệch CafeF vượt ngưỡng được chấp nhận **khi SSI, nguồn độc lập thứ ba, khớp VNDirect trong ngưỡng**. Nếu không, bộ dựng dừng. Giá chưa điều chỉnh vẫn phải khớp từng trường như trước. Có thêm 2 trường giá gốc của VNDirect bị sửa theo đa số nguồn (REE 10/06/2025, GAS 27/08/2025), cùng cách với 3 trường đã sửa trước đây.

**Số cổ phiếu cuối năm: hiệu chỉnh theo bảng cân đối kiểm toán.** Khi không có cổ phiếu quỹ, số cổ phiếu cuối năm phải bằng vốn cổ phần ÷ 10.000. Bốn năm VNDirect lệch với báo cáo kiểm toán:

| Mã | Ngày | VNDirect | Bảng cân đối ÷ mệnh giá | Chênh |
|---|---|---:|---:|---:|
| GAS | 31/12/2023 | 2.296.740.000 | 2.296.739.847 | −153 (nhà cung cấp làm tròn) |
| VHC | 31/12/2024 | 224.453.394 | 224.453.159 | −235 |
| GAS | 31/12/2025 | 2.412.953.106 | 2.412.949.756 | −3.350 |
| REE | 31/12/2025 | 541.648.139 | 541.658.139 | +10.000 |

Báo cáo kiểm toán quyết định số cuối năm, giống cách xử lý `capital_facts`. Dòng được ghi trạng thái `CORRECTED_BS`, giữ lại số của nhà cung cấp và lý do (mục 5).

Trong 40 dòng cuối năm: 22 `MATCHED_BS`, 4 `CORRECTED_BS`, 14 `UNCHECKED`. Các dòng `UNCHECKED` thuộc MWG, PNJ, DGC và REE 2022–2023: những năm này có cổ phiếu quỹ, mà dòng 415 ghi giá vốn chứ không phải số cổ phiếu, nên không quy đổi được.

## 5. Thay đổi CSDL

| Tệp | Nội dung |
|---|---|
| `sql/025_registry_scope.sql` | Thân `pkg_etl_api` kiểm phạm vi theo **danh mục chứng khoán đã đăng ký** (`securities`, sàn HOSE) thay cho danh sách cố định FPT/HPG/VNM ở 3 thủ tục. Nguồn PDF `<MÃ>_IR` chỉ nhận khi mã đã được chủ schema đăng ký; `ERP_ETL` không có quyền trên `COMPANIES`/`SECURITIES` nên không tự nới được phạm vi. Mã lỗi giữ nguyên (−20301/−20302/−20303). Thêm nguồn `EXPANSION_REVIEW` (CSV) |
| `sql/020_market_schema.sql`, `sql/026_share_count_corrections.sql` | `share_counts` thêm `provider_shares`, `correction_reason`; trạng thái mới `CORRECTED_BS`; ràng buộc `share_counts_c4` buộc nhất quán (đã hiệu chỉnh thì phải có số gốc khác số nhận và có lý do). 026 là migration cho schema đã có, chạy được nhiều lần, chạy **trước** 021 rồi biên dịch lại object bị vô hiệu |
| `sql/021_market_import.sql` | `share_group` nhận khối `correction` trong payload. Chỉ chấp nhận ở ngày 31/12, khi bảng cân đối không có cổ phiếu quỹ và số nhận đúng bằng vốn cổ phần ÷ mệnh giá; sai thì lỗi mới **−20537** |

Áp lên schema chính sau Data Pump `erp_design_v1_pre_ten_companies.dmp`. Tài chính nạp qua `pkg_etl_api` (đợt 81: 308/308, 21 lượt tính, 168 chỉ số mới lệch 0 so với tính độc lập). Dữ liệu thị trường nạp bằng `ERP_ETL` thật (đợt 83–85). Phần trùng nội dung với lần trước được bỏ qua, phần mới được nạp; 0 dòng bị từ chối.

## 6. Kiểm thử

| Bộ | Kết quả |
|---|---|
| Phân quyền và hiện hành/lịch sử (`check_oracle_access`) | 39/39 (thêm 1 ca phạm vi theo danh mục) |
| Lớp dữ liệu ứng dụng (`check_oracle_app_api`) | 17/17; schema chính: 440 dòng, 14 hiệu chỉnh, sàng lọc khớp tính độc lập trên 10 mã |
| Thị trường (`check_oracle_market`) | 21/21 (thêm ca 09b: lỗi −20537) |
| Audit và giám sát (`check_oracle_audit`) | 10/10 |
| API tích hợp | Schema chính 38/38; schema kiểm thử 27 đạt + 11 bỏ qua theo thiết kế |
| Đơn vị | contracts 8, API 16, web 29, ETL 12, Python 13; lint sạch |
| Playwright | 13/13 |
| Cài từ đầu vào schema mới (`ERP_INSTALL_CHECK3`) | 64 giây; 440/14/40/240/570, 240 chỉ số và 910 giá trị thị trường khớp |
| `db:verify` trên schema chính | Mọi phép kiểm khớp seed |

## 7. Giới hạn

- **DGC 2025: ý kiến kiểm toán ngoại trừ (UHY).**
  - Kiểm toán viên được bổ nhiệm sau ngày kết thúc năm nên không chứng kiến kiểm kê hàng tồn kho (hơn 950,9 tỷ đồng tại 31/12/2025).
  - Báo cáo nêu sự kiện sau ngày kết thúc năm: ngày 17/3/2026, một số nguyên lãnh đạo chủ chốt bị khởi tố liên quan vi phạm kế toán.
  - BCTC ký ngày 20/06/2026.
  - **Quyết định (30/11/2026, ADR-42):** giữ số liệu đã kiểm toán ở trạng thái VALID và công bố giới hạn tại đây; không mở quality issue, vì ý kiến ngoại trừ chỉ giới hạn ở bằng chứng về hàng tồn kho chứ không phải ý kiến trái ngược. Ý kiến ngoại trừ được ghi trong `data/expansion_verified/audit_opinions.csv` (cục bộ).
- Việc chép số từ bản scan do quy trình tự động (AI) thực hiện theo ủy quyền, không phải người duyệt hay kiểm toán độc lập. Độ tin cậy dựa trên việc khớp tuyệt đối với CafeF ở 303/308 số và các đẳng thức trên chính báo cáo.
- Giá điều chỉnh là ảnh chụp ngày 29/11/2026. Định giá vẫn theo quy tắc hồi cứu RETRO-APR01; ngày công bố từng báo cáo chưa xác minh.
