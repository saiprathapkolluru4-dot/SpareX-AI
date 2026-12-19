# SpareX – AI-Powered Industrial Spare Parts Discovery and Compatibility Matching Network

Factories lose money when a machine stops because a bearing, motor, belt, sensor or valve is missing.
The same part is often sitting unused in a nearby factory, dealer or repair shop. **SpareX** lets
factories and suppliers list their spare parts, search the whole network, get AI-powered (and explained)
suggestions, find nearby suppliers on a map, and send emergency requests that can be tracked.

**Stack:** React + Vite (frontend), Bootstrap 5, Recharts · Python FastAPI (backend) · MongoDB **or** automatic local JSON-file fallback · scikit-learn (TF-IDF text similarity) · Pandas · JWT login · OpenStreetMap.

> **Important about AI matching:** SpareX only compares text and the specifications that suppliers typed in.
> It never says a part is technically compatible. Always check the manufacturer datasheet first.

---

## Folder structure

```
SpareX_AI_Industrial_Spare_Parts_Network/
├── backend/
│   ├── requirements.txt
│   └── app/  (main.py, config.py, db.py, security.py, matching.py, seed.py)
├── frontend/
│   ├── package.json, vite.config.js, index.html
│   └── src/  (App.jsx, api.js, styles.css, pages/, components/)
├── sample_data/seed.json      (demo users, 14 parts, 23 stock entries, 4 requests)
├── tests/                     (pytest tests for the backend)
├── .env.example
├── .gitignore
├── start.bat
└── README.md
```

---

## A. Software requirements

| Software | Why | Version | Download | Verify (in PowerShell) |
|---|---|---|---|---|
| **Python** | Runs the backend and AI matching | 3.11 or 3.12 | https://www.python.org/downloads/windows/ | `python --version` |
| **Node.js + npm** | Runs the React frontend | 20 LTS or 22 LTS | https://nodejs.org | `node --version` and `npm --version` |
| **Visual Studio Code** | Editor and terminal | latest | https://code.visualstudio.com | open it from the Start menu |
| MongoDB Community *(optional)* | Real database. **Not needed** – without it SpareX stores data in `backend/data/*.json` automatically | 7 or 8 | https://www.mongodb.com/try/download/community | `mongod --version` |

Git is **not** required.

**Installation steps**
1. **Python:** run the installer. On the first screen **tick "Add python.exe to PATH"**, then click *Install Now*. Close and reopen any terminal afterwards.
2. **Node.js:** run the LTS installer and keep clicking *Next* (keep the default options).
3. **VS Code:** run the installer, keep the defaults.
4. **MongoDB (optional):** run the installer, choose *Complete*, keep "Install MongoDB as a Service" ticked. It then runs automatically on `mongodb://localhost:27017`.

## B. VS Code extensions

Open VS Code → click the **Extensions** icon (four squares, left bar, or press `Ctrl+Shift+X`) → search → click **Install**.
1. **Python** (by Microsoft) – required for Python files.
2. **Pylance** (by Microsoft) – usually installs together with Python.
3. *Optional:* **MongoDB for VS Code** – to look inside MongoDB.

## C. Project installation

1. Right-click the ZIP file → **Extract All…** → choose a simple folder such as `C:\Projects`.
2. Open VS Code → **File → Open Folder…** → choose `SpareX_AI_Industrial_Spare_Parts_Network` → *Select Folder*.
3. Open the terminal: **Terminal → New Terminal** (or `Ctrl+` ` ` ` ). It opens as PowerShell at the project folder.
4. Environment file: copy `.env.example` to `.env` (command below). The defaults work as they are.
5. Database: nothing to initialise. On the first start the backend creates the collections and **loads the sample data automatically** when the database is empty.

### D. Exact commands (PowerShell, in VS Code terminal)

**Easiest way:** double-click `start.bat` in the project folder. It checks Python/Node, creates the virtual
environment, installs everything, starts both servers and opens the browser.

**Manual way (two terminals):**

Terminal 1 – backend (project folder must be open):
```powershell
copy .env.example .env
cd backend
python -m venv venv
venv\Scripts\activate
python -m pip install --upgrade pip
pip install -r requirements.txt
python -m uvicorn app.main:app --port 8000
```
If PowerShell says *"running scripts is disabled"* when activating, run once:
`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` and answer `Y`.

Terminal 2 – frontend (click the **+** in the terminal panel to open a second terminal):
```powershell
cd frontend
npm install
npm run dev
```

## E. How to run

1. Two terminals are needed (backend and frontend). `start.bat` opens them for you.
2. **Frontend:** http://localhost:5173
3. **Backend API documentation:** http://127.0.0.1:8000/docs
4. **Check the database:** open http://127.0.0.1:8000/api/health – it shows `"database":"mongodb"` or `"database":"local-file"`. The backend terminal also prints which one is used.
5. Stop with `Ctrl+C` in each terminal.

Run the backend tests (backend venv active, from the project folder):
```powershell
python -m pytest tests -q
```
Production build of the frontend: `cd frontend` then `npm run build`.

## F. Demo logins

| Role | Email | Password |
|---|---|---|
| Factory | factory@sparex.com | Factory@123 |
| Supplier | supplier@sparex.com | Supplier@123 |
| Admin | admin@sparex.com | Admin@123 |

Other demo accounts: `factory2@sparex.com`, `factory3@sparex.com` (Factory@123) and `supplier2@sparex.com` … `supplier4@sparex.com` (Supplier@123).
**Register your own:** on the login page click **Register**, choose *Factory* or *Supplier / dealer / repair shop*, fill the form and click *Create account*.

**Quick demo path:** login as factory → *Find Parts* → type `6205 bearing` → *AI Match* → read the "Why this is suggested" lines → *Similar parts* → *Request this part*. Then logout, login as supplier → *Notifications* / *Requests* → *Accept* → *Mark shipped*.

## G. Troubleshooting

| Problem | Fix |
|---|---|
| `python` is not recognized | Reinstall Python and tick **Add python.exe to PATH**; close and reopen VS Code. Or try `py --version` and use `py` instead of `python`. |
| `npm` is not recognized | Install Node.js LTS, then close and reopen VS Code. Check with `npm --version`. |
| `ModuleNotFoundError` | The virtual environment is not active or packages are missing: `cd backend`, `venv\Scripts\activate`, `pip install -r requirements.txt`. |
| Port 8000 or 5173 already in use | Find the program: `netstat -ano \| findstr :8000`, then `taskkill /PID <number> /F`. Or close the old black server windows. |
| MongoDB connection failure | Not a problem: SpareX switches to local files and prints a message. To use MongoDB, start the *MongoDB Server* service (`net start MongoDB` in an Administrator PowerShell) and restart the backend. To force local files, set `MONGODB_URI=` (empty) in `.env`. |
| Frontend cannot connect to backend | Make sure the backend terminal is running and http://127.0.0.1:8000/api/health opens. Start the frontend with `npm run dev` (it forwards `/api` to port 8000). |
| Invalid environment variables | Delete `.env`, copy `.env.example` to `.env` again. `JWT_SECRET` must be 16+ characters; `TOKEN_HOURS` a whole number. |
| Missing dependencies | Backend: `pip install -r requirements.txt`. Frontend: `cd frontend` then `npm install`. |
| Database initialisation error / strange data | Stop the backend, delete the folder `backend\data`, start again. Sample data reloads. (With MongoDB: drop the `sparex` database.) |
| Login says wrong password after changing data | Use the demo credentials above; they exist only when the database was empty at first start. |

## Features

Registration and login (JWT), factory / supplier / admin roles, dashboard with statistics and chart, inventory add / view / edit / delete, search by name / model / manufacturer, AI matching with explanations, similar-part recommendations, nearby supplier discovery with distance and OpenStreetMap, supplier availability status, emergency requests with status tracking (pending → accepted → shipped → delivered, or rejected / cancelled), in-app notifications, admin panel (users, requests).

## Known limitations

- Locations come from a fixed list of Indian cities (no address geocoding).
- AI matching is text/spec similarity (TF-IDF); it is not a technical compatibility check.
- Passwords of demo users are visible in `sample_data/seed.json` (demo only).
- Notifications refresh every 20 seconds (no live push). No email/SMS.
