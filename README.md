# Wavy Team

ทีมพัฒนาซอฟต์แวร์ครบชุดใน skill เดียว: **Lead + Engineer + QA Tester + Code Reviewer** พร้อมเช็กลิสต์ความคืบหน้า (`PROGRESS.md` / `CHANGELOG.md`) และช่วย commit เป็นผลงานของคุณเอง สะอาด ไม่มีลายน้ำ AI

*A full dev team in one skill: Lead, Engineer, QA Tester, Code Reviewer, a progress checklist, and clean commits as your own work (no AI watermark). You run the push.*

## ทำอะไรได้ / Features
- Pipeline: Plan → Build → Test → Review → Fix → Record → Commit
- `PROGRESS.md` / `CHANGELOG.md`: บอกว่าโปรเจกต์ทำอะไรได้แล้ว กำลังทำ วางแผน และบั๊กที่รู้
- Git ปลอดภัย: ใช้ git identity ของคุณ, commit เล็กแบบ conventional, ไม่มี `Co-Authored-By` / "Generated with", ไม่ force-push
- **Agent ไม่ push** — skill พิมพ์คำสั่ง push ให้คุณรันเอง และมี hook กัน push จาก agent และ push ที่ติดลายน้ำ/ความลับ
- สแกน secret ก่อน commit

## ติดตั้ง / Install

**Claude Code (Windows)**
```powershell
powershell -ExecutionPolicy Bypass -File install.ps1
```
**Claude Code (macOS/Linux/Git Bash)**
```bash
bash install.sh            # ทุกโปรเจกต์ / all projects
bash install.sh --project  # เฉพาะโปรเจกต์นี้ / this project only
```
**claude.ai**: สร้าง zip (`bash install.sh --zip` หรือ `install.ps1 -Zip`) แล้วอัปโหลดที่ Settings → Capabilities → Skills

ตัวติดตั้งสำรองของเดิมให้อัตโนมัติ (`wavy-team.bak-<เวลา>`) แล้วเปิด Claude ใหม่

**Git hook (ไม่บังคับ แต่แนะนำ)**
```bash
bash install.sh --hooks .
```

## คำสั่ง / Commands
| คำสั่ง | ทำอะไร |
|---|---|
| `/wavy-team <งาน>` | ทำครบ pipeline |
| `/wavy-team status` | แสดงเช็กลิสต์โปรเจกต์ ไม่แก้โค้ด |
| `/wavy-team sync` | สร้าง `PROGRESS.md` ใหม่จากโค้ดและประวัติ git |
| `/wavy-team audit` | ตรวจ 8 ด้าน: ฟังก์ชัน, สิทธิ์, ฐานข้อมูล, ความปลอดภัย, ประสิทธิภาพ, คุณภาพโค้ด, responsive, เทสต์อัตโนมัติ |
| `/wavy-team review` / `test` / `fix <บั๊ก>` / `plan <ไอเดีย>` | ใช้ทีละบทบาท |
| `/wavy-team publish <repo-url>` | เตรียม commit + remote แล้วให้คำสั่ง push |
| `/wavy-team push` | ตรวจ commit ที่ยังไม่ push แล้วพิมพ์คำสั่ง push (ไม่ push เอง) |
| `/wavy-team clean commits` | ลบลายน้ำ AI จาก commit ที่ **ยังไม่ push** |

## โครงสร้าง / Layout
`SKILL.md` (หลัก) · `references/` (คู่มือแต่ละบทบาท) · `tools/` (hook, secret-scan, push-command) · `scripts/preflight.sh` · `templates/` · `examples/` · `install.sh` / `install.ps1`

## ตัวอย่าง / Examples
ดู [examples/](examples/) — FastAPI API และ MCP server

## ข้อจำกัด / Notes
- Hook กัน agent ตรวจจาก environment variable ที่เครื่องมือ AI ตั้งไว้ ไม่ใช่การรับประกัน 100%
- ตรวจ diff เองก่อน push เสมอ

## License
MIT
