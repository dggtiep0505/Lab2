# Báo cáo Lab 2: Thiết lập Môi trường DevOps & Áp dụng Nguyên tắc CALMS

**Sinh viên thực hiện:** Dương Quang Tiệp  
**MSSV:** DTC235180179  
**Lớp:** KTPM-K22B  
**Email:** dtc235180179@ictu.edu.vn  
**Môn học:** Vận hành và bảo trì phần mềm  

---

## BƯỚC 1: Cài đặt & Kiểm tra DevOps Toolchain

| Công cụ | Phiên bản / Trạng thái | Ghi chú |
|---|---|---|
| **VS Code** | `1.119.0` | Đã cài đầy đủ extensions: GitLens, Docker, YAML, Prettier, Markdown Preview Enhanced |
| **Git** | `git version 2.56.0.windows.2` | Đã cấu hình `user.name = "Duong Quang Tiep"` và `user.email = "dtc235180179@ictu.edu.vn"` |
| **Docker Desktop** | `Docker version 29.8.2` / `Compose v5.6.0` | Chạy WSL 2 Engine (`docker-desktop`) |
| **Node.js** | `v26.13.0` | Hỗ trợ chạy và kiểm thử script local |

Script kiểm tra nhanh: [devops-check.sh](./devops-check.sh).

---

## BƯỚC 2: Automation — Script Tự động hóa Đầu tiên

### 2.1 Bài toán & Giải pháp

**Bài toán:** Team có 5 developer, mỗi người tự cài đặt môi trường dev (Node.js, dependencies, cấu trúc thư mục) mất ~2 giờ cho mỗi thành viên mới.

**Giải pháp tự động hóa:**
- Xây dựng **Automation Script** (`setup-dev-env.sh` cho Bash/Git Bash/Linux/macOS và `setup-dev-env.ps1` cho Windows PowerShell) kết hợp chuẩn hóa file cấu hình (`package.json`, `.env.example`, `config/app.config.json`, `Dockerfile`).
- Khi có thành viên mới, chỉ cần chạy **1 lệnh duy nhất**:
  ```bash
  bash setup-dev-env.sh ./my-devops-app
  # hoặc trên PowerShell:
  .\setup-dev-env.ps1 -ProjectDir .\my-devops-app
  ```
- Script tự động thực hiện 5 bước trong vài giây (< 2 phút):
  1. Kiểm tra toàn bộ DevOps toolchain (`git`, `node`, `npm`, `docker`, `code`).
  2. Khởi tạo cấu trúc thư mục chuẩn (`src/`, `tests/`, `docs/`, `config/`, `scripts/`).
  3. Sinh sẵn các file mẫu (`.gitignore`, `.env.example`, `package.json`, `src/index.js`, `tests/health.test.js`, `docs/README.md`).
  4. Khởi tạo Git repository (`git init`).
  5. Chạy smoke test (`npm test`) để xác nhận môi trường sẵn sàng.

---

## BƯỚC 3: Lean — Tối ưu với Docker

- Đã tạo [Dockerfile](./Dockerfile) dựa trên `node:18-alpine`, [package.json](./package.json), và [server.js](./server.js) lắng nghe cổng `3000`.
- Build image: `docker build -t devops-lab2-app .`
- Chạy container: `docker run -d -p 3000:3000 --name lab2-app devops-lab2-app`
- Kiểm tra endpoint: `curl http://localhost:3000`

**Trả lời câu hỏi Notes:**
> *Bạn gửi Docker image đã build `"devops-lab2-app"` cho developer khác để họ chạy trên máy họ. Kết quả chạy là gì?*

**Trả lời:** Khi developer khác chạy container từ image `devops-lab2-app` trên bất kỳ hệ điều hành nào (Windows, macOS, hay Linux) với bất kỳ phiên bản Node.js nào đang cài sẵn trên máy host (ví dụ máy host cài Node v26 trên Windows), ứng dụng bên trong container vẫn chạy trên **Node.js v18.x.x** và nền tảng **Linux** (`"platform": "linux"`), trả về JSON giống hệt nhau. Điều này loại bỏ hoàn toàn lãng phí *"It works on my machine"* theo nguyên tắc **Lean**.

---

## BƯỚC 4: DevOps Toolchain Map + Tổng kết CALMS

### 4.1 Sơ đồ DevOps Toolchain Map

```mermaid
flowchart LR
    P["1. Plan\nGitHub Projects, Jira"] --> C["2. Code\nVS Code, Git, GitHub"]
    C --> B["3. Build\nMaven, npm, Docker Build"]
    B --> T["4. Test\nPostman/Newman, SonarQube, OWASP ZAP"]
    T --> A["5. Artifact / Release\nNexus, Docker Hub"]
    A --> D["6. Deploy\nDocker, Terraform, AWS"]
    D --> O["7. CI/CD Orchestration\nGitHub Actions, Jenkins"]
    O --> M["8. Monitor & Feedback\nPrometheus, Grafana"]
    M -.-> P
```

### 4.2 Bảng Công cụ DevOps đã Học

| Giai đoạn | Công cụ | Đã dùng ở lab nào? | Mục đích |
|-----------|---------|:---:|----------|
| **Plan** | GitHub Projects | — | Quản lý task, roadmap |
| **Code** | Git + GitHub | Lab 1, 5 | Quản lý mã nguồn |
| **Code** | VS Code | Lab 2 | IDE lập trình & tích hợp DevOps extensions |
| **Build** | Maven / npm | Lab 2, 7 | Build project & quản lý dependencies |
| **Test** | Postman/Newman | Lab 6 | Kiểm thử API tự động |
| **Test** | SonarQube | Lab 6, 7 | Phân tích mã nguồn tĩnh (Static Analysis) |
| **Test** | OWASP ZAP | Lab 6 | Kiểm thử bảo mật (DAST) |
| **Artifact** | Nexus | Lab 7 | Quản lý artifact / package repository |
| **Deploy** | Docker | Lab 2, 7, 8 | Container hóa ứng dụng, đồng nhất môi trường |
| **Deploy** | Terraform | Lab 3 | Infrastructure as Code (IaC) |
| **Deploy** | AWS | Lab 3 | Cloud infrastructure |
| **CI/CD** | GitHub Actions | Lab 1 | Tự động kiểm tra và deploy web |
| **CI/CD** | Jenkins | Lab 7 | Điều phối CI/CD pipeline |
| **Monitor** | Prometheus + Grafana | Lab 8 | Thu thập metrics, dashboard & cảnh báo |

### 4.3 Tổng kết — CALMS trong Thực tế

| Nguyên tắc | Bạn đã làm gì? | Lab nào? |
|-----------|---------------|:---:|
| **C**ulture | Team workflow với Git Flow + Code Review | Lab 5 |
| **A**utomation | CI/CD pipeline tự động deploy website | Lab 1 |
| **A**utomation | **Viết script `setup-dev-env.sh` / `.ps1` tự động kiểm tra toolchain, tạo cấu trúc dự án và chạy test trong 1 lệnh** | Lab 2 |
| **L**ean | Docker — đóng gói ứng dụng vào container, môi trường nhất quán mọi nơi | Lab 2 |
| **L**ean | Infrastructure as Code — không cấu hình thủ công | Lab 3 |
| **M**easurement | Test reports (Newman, SonarQube metrics) | Lab 6 |
| **M**easurement | Pipeline duration, success rate | Lab 7 |
| **S**haring | Code Review trên GitHub | Lab 5 |
| **S**haring | Vẽ DevOps Toolchain Map & viết tài liệu hướng dẫn | Lab 2 |

---

## BƯỚC 5: CALMS Self-Assessment

### 5.1 Tự Đánh giá DevOps Maturity (Cá nhân)

| Nguyên tắc | 1 (Yếu) | 3 (Trung bình) | 5 (Xuất sắc) | Điểm của bạn |
|-----------|---------|---------------|-------------|:---:|
| **C**ulture | Dev vs Ops đổ lỗi cho nhau | Dev với Ops ngồi chung team | Mọi người cùng chịu trách nhiệm production | **4/5** |
| **A**utomation | Deploy thủ công 100% | Có CI/CD cho 1 số project | Toàn bộ pipeline tự động | **4/5** |
| **L**ean | Setup môi trường mất > 1 ngày | Có script, Docker 1 phần | 1 lệnh → môi trường sẵn sàng | **4/5** |
| **M**easurement | Không biết app có đang chạy không | Có monitoring cơ bản | Dashboard real-time + alert | **2/5** |
| **S**haring | Mỗi người tự biết, không document | Có wiki nội bộ | Code review + post-mortem + knowledge sharing | **3/5** |
| **TỔNG** | | | | **17/25** |

### 5.2 Kế hoạch Cải thiện (3 hành động cụ thể)

1. **Cải thiện Measurement (2/5 → 4/5):** Thiết lập logging có cấu trúc (JSON logs), health-check endpoint (`/health`) và tích hợp giám sát cơ bản (Prometheus/Grafana hoặc Uptime monitoring) cho mọi service khi chạy container.
2. **Cải thiện Sharing (3/5 → 5/5):** Chuẩn hóa `README.md`, sơ đồ kiến trúc (Mermaid/Toolchain Map) và checklist PR/Code Review trong mọi repository để thành viên mới dễ dàng nắm bắt hệ thống.
3. **Cải thiện Automation & Lean (4/5 → 5/5):** Kết hợp script `setup-dev-env` với Docker Compose và GitHub Actions CI để tự động lint, test, build Docker image ngay mỗi lần push code.
