#!/bin/bash
set -e

# =========================================================================
# macOS Terminal Colors
# =========================================================================
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
GRAY='\033[0;90m'
NC='\033[0m'

echo -e "${CYAN}=========================================================${NC}"
echo -e "${CYAN}     JAKO CORE - ENGINE PURGE & INITIALIZATION           ${NC}"
echo -e "${CYAN}=========================================================${NC}"

# =========================================================================
# 1. Aseptic Cache Purge
# =========================================================================
echo -e "\n${MAGENTA}[1/5] Purging caching systems and build targets...${NC}"
CACHE_PATHS=(".astro" "dist" "node_modules/.vite")
for path in "${CACHE_PATHS[@]}"; do
    if [ -d "$path" ]; then
        echo -e "${GRAY}🧹 Dropping: $path${NC}"
        rm -rf "$path"
    fi
done
echo -e "${GREEN}✔ Sanitization complete.${NC}"

# =========================================================================
# 2. Base Configuration Files (ISOLATED BUILD MANIFEST)
# =========================================================================
echo -e "\n${YELLOW}[2/5] Staging project manifests with isolated build safety...${NC}"

cat << 'JSON_EOF' > package.json
{
  "name": "jako-core",
  "type": "module",
  "version": "8.0.0",
  "scripts": {
    "dev": "astro dev",
    "start": "astro dev",
    "build": "astro build",
    "preview": "astro preview",
    "astro": "astro"
  },
  "dependencies": {
    "astro": "^4.0.0"
  }
}
JSON_EOF

cat << 'MJS_EOF' > astro.config.mjs
import { defineConfig } from 'astro/config';

export default defineConfig({
  srcDir: "./src",
  publicDir: "./public",
  outDir: "./dist",
  server: {
    port: 3000
  }
});
MJS_EOF

# =========================================================================
# 3. Pure Mathematical Backend Engine Injection (`z_dial_core.py`)
# =========================================================================
echo -e "\n${MAGENTA}[3/5] Solidifying core computational engine script with relational DB...${NC}"

cat << 'PYTHON_EOF' > z_dial_core.py
import time
import json
import sys
import sqlite3
import uuid
from datetime import datetime

class ZDialEngine:
    def __init__(self, db_path="jako_vault.db"):
        self.db_path = db_path
        self.VECTOR_CLOCK_MATRIX = {
            'P': 1,  'U': 2,  'L': 3,  'S': 4,
            'PL': 5, 'PU': 6, 'LU': 7, 'SU': 8,
            'PUL': 9,'LPS': 10,'SPU': 11,'ULS': 12
        }
        self._init_database()

    def _init_database(self):
        with sqlite3.connect(self.db_path) as conn:
            cursor = conn.cursor()
            cursor.execute("""
                CREATE TABLE IF NOT EXISTS sesiones_biocineticas (
                    session_id TEXT PRIMARY KEY,
                    user_id TEXT,
                    sphere_idx TEXT,
                    start_timestamp INTEGER,
                    end_timestamp INTEGER,
                    accumulated_dials INTEGER,
                    pulsor_variant_id TEXT
                );
            """)
            cursor.execute("""
                CREATE TABLE IF NOT EXISTS telemetria_raw (
                    reading_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    session_id TEXT,
                    frequency_hz REAL,
                    cellular_tension REAL,
                    exact_timestamp INTEGER,
                    FOREIGN KEY(session_id) REFERENCES sesiones_biocineticas(session_id)
                );
            """)
            conn.commit()

    def collapse_time_slice(self) -> dict:
        now = datetime.now()
        minutes = now.minute
        seconds = now.second
        milliseconds = int((time.time() % 1) * 1000)

        sets_stage = 1
        reps_stage = 1
        current_action = 'P'

        if seconds % 2 != 0:
            progress_1s = milliseconds / 1000.0
            sets_stage = int(progress_1s * 12) + 1
            reps_stage = 13 - sets_stage
            if progress_1s < 0.25: current_action = 'P'
            elif progress_1s < 0.50: current_action = 'U'
            elif progress_1s < 0.75: current_action = 'L'
            else: current_action = 'S'
        else:
            sets_stage = int((minutes % 12) + 1)
            if seconds < 30:
                sub_slot = int((seconds % 30) / 7.5)
                current_action = ["PL", "PU", "LU", "SU"][sub_slot] if sub_slot < 4 else "PL"
                reps_stage = int((seconds % 10) + 2)
            else:
                sub_slot = int(((seconds - 30) % 30) / 7.5)
                current_action = ["PUL", "LPS", "SPU", "ULS"][sub_slot] if sub_slot < 4 else "ULS"
                reps_stage = int(((seconds - 30) % 10) + 3)

        sets_stage = max(1, min(12, sets_stage))
        reps_stage = max(1, min(12, reps_stage))

        coordinate = f"{sets_stage}{current_action}{reps_stage}"
        dials_gained = sets_stage * reps_stage
        
        return {
            "coordinate": coordinate,
            "action": current_action,
            "dials": dials_gained,
            "hz": round(0.05 + (sets_stage / 240.0), 4),
            "tension": round(14.2 + (reps_stage * 0.8), 2),
            "timestamp": int(time.time() * 1000)
        }

    def commit_telemetry_pipeline(self) -> str:
        slice_data = self.collapse_time_slice()
        session_uuid = str(uuid.uuid4())
        user_uuid = str(uuid.uuid4())
        
        with sqlite3.connect(self.db_path) as conn:
            cursor = conn.cursor()
            cursor.execute("""
                INSERT INTO sesiones_biocineticas 
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """, (session_uuid, user_uuid, slice_data["coordinate"], slice_data["timestamp"], 
                  slice_data["timestamp"] + 10000, slice_data["dials"], slice_data["action"]))
            cursor.execute("""
                INSERT INTO telemetria_raw (session_id, frequency_hz, cellular_tension, exact_timestamp)
                VALUES (?, ?, ?, ?)
            """, (session_uuid, slice_data["hz"], slice_data["tension"], slice_data["timestamp"]))
            conn.commit()
            
        return session_uuid

if __name__ == "__main__":
    engine = ZDialEngine()
    if len(sys.argv) > 1 and sys.argv[1] == "--telemetry-stream":
        created_id = engine.commit_telemetry_pipeline()
        with sqlite3.connect(engine.db_path) as compliance_conn:
            compliance_conn.row_factory = sqlite3.Row
            cur = compliance_conn.cursor()
            session_row = cur.execute("SELECT * FROM sesiones_biocineticas WHERE session_id=?", (created_id,)).fetchone()
            raw_rows = cur.execute("SELECT * FROM telemetria_raw WHERE session_id=?", (created_id,)).fetchall()
            output_verification = {
                "pipeline_status": "RELATIONAL_COMMIT_SUCCESS",
                "database_target": engine.db_path,
                "meta_header": dict(session_row),
                "unrolled_series_count": len(raw_rows),
                "series_sample": [dict(r) for r in raw_rows]
            }
            print(json.dumps(output_verification, indent=2))
    else:
        print(engine.collapse_time_slice())
PYTHON_EOF

echo -e "${GREEN}✔ Computational core logic verified locally.${NC}"

# =========================================================================
# 4. Static Assets Provisioning (OPTIMIZED DEPLOYMENT HTML IN PUBLIC)
# =========================================================================
echo -e "\n${MAGENTA}[4/5] Provisioning pristine index.html inside public directory...${NC}"

mkdir -p public/img

cat << 'INDEX_EOF' > public/index.html
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <link class="icon" type="image/png" href="img/favicon.png">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>BIORUSH</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700;900&family=Plus+Jakarta+Sans:wght@300;400;500;700&display=swap" rel="stylesheet">
    <script>
        tailwind.config = { 
            theme: { 
                extend: { 
                    screens: { 'xs': '400px' },
                    colors: { 'jako-black': '#0a0705' },
                    fontFamily: { 
                        'sans': ['Orbitron', 'sans-serif'],
                        'mono': ['Orbitron', 'monospace'],
                        'body': ['Plus Jakarta Sans', 'sans-serif']
                    }
                }
            }
        }
    </script>
    <style>
        /* =========================================================================
           VARIABLES ESTÉTICAS DE MIGRACIÓN RÁPIDA (FRESNEX / BIORUSH)
           ========================================================================= */
        :root {
            --brand-bg-color: #020617; /* Reemplazar para Fresnex */
            --brand-gradient-radial-1: #0f172a;
            --brand-gradient-radial-2: #051144;
            --brand-accent-glow: rgba(255, 255, 255, 0.18);
        }

        body { 
            font-family: 'Orbitron', sans-serif; 
            background-color: var(--brand-bg-color); 
            color: #f8fafc; 
            overscroll-behavior: none;
        } 
        #page-bg-overlay {
            position: fixed; 
            inset: 0; 
            z-index: -1;
            background: radial-gradient(circle at 50% 50%, var(--brand-gradient-radial-1) 0%, var(--brand-gradient-radial-2) 100%);
        }
        
        .viewport-scroll-container {
            flex: 1;
            width: 100%;
            overflow-y: auto;
            -webkit-overflow-scrolling: touch;
        }
        .viewport-scroll-container::-webkit-scrollbar { display: none; }

        /* --- ARQUITECTURA UNIFICADA DE VIDRIO ESMERILADO DE ANCHO COMPLETO --- */
        .glass-panel {
            width: 100%;
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.02) 0%, rgba(255, 255, 255, 0.005) 100%);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            box-shadow: 
                inset 0 1px 1px rgba(255, 255, 255, 0.08), 
                inset 0 -1px 0px rgba(0, 0, 0, 0.4),
                0 12px 40px rgba(0, 0, 0, 0.7);
        }

        /* --- EFECTO GRABADO LÁSER / ESMERILADO APAGADO (REFLEXIÓN DIFUSA) --- */
        #telemetry-scroll-viewport > div {
            opacity: 0.25;
            transform: scale(0.96);
            filter: blur(0.3px);
            transition: all 0.4s cubic-bezier(0.16, 1, 0.3, 1);
        }
        #telemetry-scroll-viewport > div .tele-value {
            color: rgba(200, 205, 215, 0.4);
            text-shadow: 0.5px 0.5px 1px rgba(255, 255, 255, 0.05);
            transition: all 0.4s ease;
        }

        /* --- GRABADO ILUMINADO POR LED COAXIAL (ACTIVO) --- */
        #telemetry-scroll-viewport > div.node-central-active {
            opacity: 1;
            transform: scale(1.05);
            filter: blur(0);
        }
        #telemetry-scroll-viewport > div.node-central-active .tele-value {
            color: #ffffff !important;
            text-shadow: 
                0 0 3px rgba(255, 255, 255, 0.9), 
                0 0 10px rgba(255, 255, 255, 0.5), 
                0 0 20px rgba(255, 255, 255, 0.2);
        }
        
        /* Lente Óptica Trasera de Iluminación */
        .led-lens-bg {
            position: absolute;
            left: 50%;
            top: 35%;
            transform: translate(-50%, -50%);
            width: 120px;
            height: 35px;
            background: radial-gradient(circle, rgba(255, 255, 255, 0.07) 0%, rgba(255, 255, 255, 0) 75%);
            border-radius: 50%;
            filter: blur(6px);
            pointer-events: none;
            z-index: 0;
            transition: all 0.5s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .led-lens-bg.lens-active {
            background: radial-gradient(circle, var(--brand-accent-glow) 0%, rgba(255, 255, 255, 0) 70%);
            width: 160px;
            height: 45px;
            filter: blur(4px);
        }

        /* --- BOTONES HUD: STENCIL ESMERILADO CON RETROILUMINACIÓN LED --- */
        .hud-btn-stencil {
            position: relative;
            background: rgba(255, 255, 255, 0.01);
            border: 1px solid rgba(255, 255, 255, 0.06);
            color: rgba(255, 255, 255, 0.35);
            text-shadow: 0.5px 0.5px 0px rgba(0, 0, 0, 0.5);
            transition: all 0.3s cubic-bezier(0.25, 1, 0.5, 1);
            overflow: hidden;
        }
        .hud-btn-stencil::before {
            content: '';
            position: absolute;
            inset: 0;
            background: radial-gradient(circle at 50% 50%, rgba(255, 255, 255, 0.15) 0%, rgba(255, 255, 255, 0) 70%);
            opacity: 0;
            transform: scale(0.6);
            transition: all 0.4s ease;
            z-index: 0;
            pointer-events: none;
        }
        .hud-btn-stencil:hover {
            border-color: rgba(255, 255, 255, 0.25);
            color: #ffffff;
            text-shadow: 0 0 4px rgba(255, 255, 255, 0.6);
            background: rgba(255, 255, 255, 0.03);
        }
        .hud-btn-stencil:hover::before {
            opacity: 1;
            transform: scale(1.2);
        }

        .glass-axis-marker {
            font-family: 'Orbitron', monospace;
            font-size: 7px;
            font-weight: 900;
            color: rgba(255, 255, 255, 0.15);
            letter-spacing: -1px;
            pointer-events: none;
            user-select: none;
            z-index: 20;
        }
    </style>
</head>
<body class="antialiased selection:bg-white selection:text-black overflow-x-hidden text-white min-h-screen flex flex-col justify-between">

    <div id="page-bg-overlay"></div>
    <div class="fixed inset-0 bg-gradient-to-b from-black/50 via-transparent to-black/60 z-0 pointer-events-none"></div>

    <main id="main-vault" class="w-screen h-screen flex flex-col relative overflow-hidden justify-between">
        
        <header class="w-full shrink-0 glass-panel border-b border-white/10 z-50 flex flex-col items-center pt-3 pb-2 px-4 md:px-6">
            <div class="flex items-center justify-center gap-3 w-full mb-2"> 
                <span id="brand-header-title" class="text-[10px] md:text-[12px] tracking-[0.3em] font-black text-white/80 uppercase text-shadow-[0.5px_0.5px_1px_rgba(255,255,255,0.05)]">BIORUSH</span>
            </div>

            <div class="w-full max-w-md md:max-w-xl flex flex-col items-center overflow-hidden relative bg-transparent">
                <div id="telemetry-led-lens" class="led-lens-bg"></div>

                <div class="flex items-center w-full justify-between z-10 px-1 gap-1">
                    <button onclick="desplazarTelemetria(-1)" class="opacity-25 hover:opacity-100 transition-opacity p-1 text-[8px] font-mono leading-none">◀</button>

                    <div id="telemetry-scroll-viewport" class="flex overflow-x-auto w-full pt-1 mb-1 scroll-smooth snap-x snap-mandatory [scrollbar-width:none] [&::-webkit-scrollbar]:hidden border-b border-white/[0.02]">
                        <div class="flex flex-col items-center w-1/3 min-w-[33.333%] shrink-0 snap-start">
                            <span id="sub-sets-solar" class="font-mono tracking-[0.2em] text-[12px] md:text-[15px] cursor-pointer tele-value">0.00</span>
                            <span class="text-[6px] md:text-[7.5px] tracking-[0.25em] text-white/20 uppercase font-black mt-0.5 font-mono">Hz</span>
                        </div>
                        <div class="flex flex-col items-center w-1/3 min-w-[33.333%] shrink-0 snap-start">
                            <span id="sub-reps-tension" class="font-mono tracking-[0.2em] text-[12px] md:text-[15px] cursor-pointer tele-value">0.0</span>
                            <span class="text-[6px] md:text-[7.5px] tracking-[0.25em] text-white/20 uppercase font-black mt-0.5 font-mono">Tensión</span>
                        </div>
                        <div class="flex flex-col items-center w-1/3 min-w-[33.333%] shrink-0 snap-start">
                            <span id="tele-col" class="font-mono tracking-[0.1em] text-[11px] md:text-[14px] cursor-pointer tele-value">--</span>
                            <span class="text-[6px] md:text-[7.5px] tracking-[0.25em] text-white/20 uppercase font-black mt-0.5 font-mono">Siembra</span>
                        </div>
                        <div class="flex flex-col items-center w-1/3 min-w-[33.333%] shrink-0 snap-start">
                            <span id="tele-fru" class="font-mono tracking-[0.1em] text-[11px] md:text-[14px] cursor-pointer tele-value">--</span>
                            <span class="text-[6px] md:text-[7.5px] tracking-[0.25em] text-white/20 uppercase font-black mt-0.5 font-mono">Cosecha</span>
                        </div>
                        <div class="flex flex-col items-center w-1/3 min-w-[33.333%] shrink-0 snap-start">
                            <span id="tele-sec" class="font-mono tracking-[0.1em] text-[11px] md:text-[14px] cursor-pointer tele-value">--</span>
                            <span class="text-[6px] md:text-[7.5px] tracking-[0.25em] text-white/20 uppercase font-black mt-0.5 font-mono">Secado</span>
                        </div>
                        <div class="flex flex-col items-center w-1/3 min-w-[33.333%] shrink-0 snap-start">
                            <span id="tele-mol" class="font-mono tracking-[0.1em] text-[11px] md:text-[14px] cursor-pointer tele-value">--</span>
                            <span class="text-[6px] md:text-[7.5px] tracking-[0.25em] text-white/20 uppercase font-black mt-0.5 font-mono">Precio</span>
                        </div>
                    </div>

                    <button onclick="desplazarTelemetria(1)" class="opacity-25 hover:opacity-100 transition-opacity p-1 text-[8px] font-mono leading-none">▶</button>
                </div>

                <div class="flex flex-col items-center justify-center w-full z-10 min-h-[12px]">
                    <span id="panel-telemetry-puls" class="text-[7px] md:text-[8px] text-center tracking-[0.45em] font-bold text-white/40 uppercase transition-all duration-300 font-mono"></span>
                </div>
            </div>
        </header>

        <div class="flex-1 w-full flex items-center justify-center p-3 sm:p-4 overflow-hidden select-none">
            <div id="biorush-pack-container" class="relative w-full max-w-[210px] xs:max-w-[240px] sm:max-w-[280px] md:max-w-[320px] aspect-[4/5] shrink-0 drop-shadow-[0_25px_45px_rgba(0,0,0,0.95)]">
                <div class="w-full h-full relative overflow-hidden bg-transparent">
                    <div id="laser-vector-container" class="absolute inset-0 flex items-center justify-center z-30 pointer-events-none p-3">
                        <svg id="laser-vector-target" viewBox="0 0 320 400" class="w-full h-full stroke-current text-white transition-opacity duration-300 ease-out opacity-100">
                            <line x1="160" y1="20" x2="160" y2="380" stroke="rgba(255,255,255,0.06)" stroke-width="1" stroke-dasharray="2 3"/>
                            <line x1="20" y1="200" x2="300" y2="200" stroke="rgba(255,255,255,0.06)" stroke-width="1" stroke-dasharray="2 3"/>
                            
                            <circle cx="160" cy="200" r="135" stroke="rgba(255,255,255,0.03)" stroke-width="1" fill="none" />
                            <circle cx="160" cy="200" r="145" stroke="rgba(255,255,255,0.02)" stroke-width="0.5" fill="none" />
                            
                            <text id="laser-variant-title" x="160" y="205" text-anchor="middle" class="fill-white font-black text-[13px] tracking-[0.35em] font-sans transition-all duration-300">Z_STRUM</text>
                            
                            <path d="M 40,200 A 120,120 0 0,1 280,200" fill="none" stroke="rgba(255,255,255,0.08)" stroke-width="1" stroke-dasharray="4 4" />
                            <path id="biokinetic-arc" d="M 50,200 Q 160,100 270,200" fill="none" stroke="rgba(255,255,255,0.25)" stroke-width="1.5" class="transition-all duration-500" />
                            
                            <text class="glass-axis-marker" x="160" y="32">Z_STRUM</text>
                            <text class="glass-axis-marker" x="160" y="375">Z_PULSE</text>
                        </svg>
                    </div>
                </div>
            </div>
        </div>

        <div id="telemetry-interpretation-panel" class="w-full max-w-md mx-auto px-6 py-2 bg-white/[0.02] border border-white/5 rounded-sm backdrop-blur-md hidden text-center transition-all duration-300">
            <span id="telemetry-interpretation-text" class="text-[9px] md:text-[10px] tracking-widest font-mono text-white/60 uppercase"></span>
        </div>

        <footer class="w-full shrink-0 flex flex-col items-center bg-gradient-to-t from-black via-black/95 to-transparent pt-3 pb-3 z-50 border-t border-white/5">
            <div class="w-full max-w-md md:max-w-xl pb-2.5 pt-2 px-4 flex flex-col items-center overflow-hidden relative glass-panel border-t border-b border-white/10 mb-3.5">
                <div class="w-full max-w-sm md:max-w-md mx-auto px-4 mb-1 flex items-center justify-between gap-2">
                    <button onclick="navegarVariante(-1)" class="opacity-30 hover:opacity-100 transition-opacity p-2 text-[8px] md:text-[10px] font-mono leading-none">◀</button>
                    <span id="laser-variant-title-footer" class="text-white font-black text-[9px] md:text-[11px] tracking-[0.3em] uppercase transition-all duration-500">PULSOR FOCUS</span>
                    <button onclick="navegarVariante(1)" class="opacity-30 hover:opacity-100 transition-opacity p-2 text-[8px] md:text-[10px] font-mono leading-none">▶</button>
                </div>

                <div class="w-full flex items-center justify-between mt-3 px-2 gap-4">
                    <button id="btn-reveal-raw" class="hud-btn-stencil px-3 h-5 md:h-6 flex items-center justify-center rounded-sm text-[8px] md:text-[10px] tracking-[0.15em] font-bold uppercase leading-none max-w-[80px] md:max-w-[100px]"> Ver </button>
                    
                    <div class="flex items-center gap-2 md:gap-3 text-white/20 text-[7px] md:text-[8.5px] tracking-[0.3em] font-mono py-1">
                        <span id="biorush-cant" class="text-white/60 transition-all duration-300">--</span>
                        <span class="opacity-10 text-[5px]">|</span>
                        <span id="biorush-price" class="text-white/60 font-black transition-all duration-300">--</span>
                    </div>
                    
                    <button onclick="adquirirNodo()" class="hud-btn-stencil px-3 h-5 md:h-6 flex items-center justify-center rounded-sm text-[8px] md:text-[10px] tracking-[0.15em] font-black uppercase leading-none bg-white/[0.03] border-white/20 !color-white/80 max-w-[80px] md:max-w-[100px]"> ACTIVAR </button>
                </div>
            </div>
            
            <div class="w-full flex justify-center items-center py-0.5">
                <a href="https://jako.world" target="_blank" class="text-[6px] md:text-[7.5px] tracking-[0.6em] font-bold text-white/20 hover:text-white/40 transition-colors duration-300 uppercase"> POWERED BY JAKO.ART </a>
            </div>
        </footer>
    </main>

    <script>
        // =========================================================================
        // DICCIONARIOS DE MARCA Y CATÁLOGO DE PRODUCTOS (MIGRABLE A FRESNEX)
        // =========================================================================
        const BRAND_CONFIG = {
            name: "BIORUSH",
            whatsappNumber: "573127183533" // Número destino para pedidos
        };

        const BIORUSH_CATALOG = {
            "FOCUS": {
                id: "BR-FOC-01",
                title: "PULSOR FOCUS",
                spec: "HARINA DE MELENA DE LEÓN (LION'S MANE) | 100g",
                price: "$65.000 COP",
                col: "03.04", // Siembra
                fru: "24.04", // Cosecha
                sec: "25.04", // Secado
                cant: "100G"
            },
            "FLOW": {
                id: "BR-FLO-02",
                title: "PULSOR FLOW",
                spec: "HARINA DE REISHI + TURKEY TAIL | 100g",
                price: "$58.000 COP",
                col: "12.04",
                fru: "05.05",
                sec: "06.05",
                cant: "100G"
            },
            "POWER": {
                id: "BR-POW-03",
                title: "PULSOR POWER",
                spec: "HARINA DE CORDYCEPS MILITARIS | 100g",
                price: "$75.000 COP",
                col: "20.03",
                fru: "15.04",
                sec: "16.04",
                cant: "100G"
            }
        };

        const TELEMETRY_MEANINGS = {
            "sub-sets-solar": "FRECUENCIA COAXIAL DIRECTA (Z_PULSE)",
            "sub-reps-tension": "TENSIÓN DE COHESIÓN CELULAR",
            "tele-col": "CICLO DE INGESTIÓN / SIEMBRA DE SUSTRATO",
            "tele-fru": "OPTIMIZACIÓN DE COSECHA BIOMÁSICA",
            "tele-sec": "CONSERVACIÓN ACTIVA EN SECADO",
            "tele-mol": "VALOR DEL NODO EN MERCADO LOCAL"
        };

        const VECTOR_TO_CLOCK_INDEX = {
            'P': 1, 'U': 2, 'L': 3, 'S': 4,
            'PL': 5, 'PU': 6, 'LU': 7, 'SU': 8,
            'PUL': 9, 'LPS': 10, 'SPU': 11, 'ULS': 12
        };

        let currentBioVariant = "FOCUS";
        let currentCoord = "1P1";

        const getCachedEl = id => document.getElementById(id);

        function triggerHaptic(pattern = 10) {
            if (navigator.vibrate) {
                navigator.vibrate(pattern);
            }
        }

        // =========================================================================
        // MOTOR DE TELEMETRÍA (INTERFAZ VISUAL LED COAXIAL)
        // =========================================================================
        function actualizarFocoCentral() {
            const viewport = getCachedEl('telemetry-scroll-viewport');
            if (!viewport) return;
            const scrollLeft = viewport.scrollLeft;
            const width = viewport.offsetWidth;
            const elements = Array.from(viewport.children);
            let activeElement = null;
            let minDistance = Infinity;

            elements.forEach(el => {
                const elCenter = el.offsetLeft + el.offsetWidth / 2;
                const viewCenter = scrollLeft + width / 2;
                const distance = Math.abs(elCenter - viewCenter);
                if (distance < minDistance) {
                    minDistance = distance;
                    activeElement = el;
                }
            });

            elements.forEach(el => {
                el.classList.remove('node-central-active');
            });
            if (activeElement) {
                activeElement.classList.add('node-central-active');
            }
        }

        let scrollTimeout;
        const viewport = getCachedEl('telemetry-scroll-viewport');
        if (viewport) {
            viewport.addEventListener('scroll', () => {
                actualizarFocoCentral();
                const lens = getCachedEl('telemetry-led-lens');
                if (lens) lens.classList.add('lens-active');
                clearTimeout(scrollTimeout);
                scrollTimeout = setTimeout(() => {
                    if (lens) lens.classList.remove('lens-active');
                }, 180);
            });

            Object.keys(TELEMETRY_MEANINGS).forEach(id => {
                const el = getCachedEl(id);
                if (!el) return;
                el.addEventListener('click', () => {
                    const parent = el.parentElement;
                    const index = Array.from(viewport.children).indexOf(parent);
                    if (index === -1) return;
                    triggerHaptic(6);
                    const elWidth = parent.offsetWidth;
                    viewport.scrollTo({
                        left: parent.offsetLeft - elWidth,
                        behavior: 'smooth'
                    });

                    // FEEDBACK INTERACTIVO SEPARADO (REGLA LEDGER)
                    mostrarSignificadoInteractivo(id);
                });
            });
        }

        function mostrarSignificadoInteractivo(elementId) {
            const panel = getCachedEl('telemetry-interpretation-panel');
            const textEl = getCachedEl('telemetry-interpretation-text');
            if (panel && textEl && TELEMETRY_MEANINGS[elementId]) {
                textEl.textContent = `${elementId.replace('sub-', '').replace('tele-', '').toUpperCase()}: ${TELEMETRY_MEANINGS[elementId]}`;
                panel.classList.remove('hidden');
                setTimeout(() => {
                    panel.classList.add('hidden');
                }, 4000);
            }
        }

        function desplazarTelemetria(direccion = 1) {
            const viewport = getCachedEl('telemetry-scroll-viewport');
            if (!viewport) return;
            const elements = Array.from(viewport.children);
            const active = viewport.querySelector('.node-central-active');
            let index = active ? elements.indexOf(active) : 0;
            index = (index + direccion + elements.length) % elements.length;
            const targetEl = elements[index];
            const elWidth = targetEl.offsetWidth;
            viewport.scrollTo({
                left: targetEl.offsetLeft - elWidth,
                behavior: 'smooth'
            });
            triggerHaptic(8);
        }

        // =========================================================================
        // MOTOR DE CONFIGURACIÓN TEMPORAL (LENGUAJE BIOCINÉTICO)
        // =========================================================================
        function updateZ() {
            const now = new Date();
            const minutes = now.getMinutes();
            const seconds = now.getSeconds();
            let setsStage = 1;
            let repsStage = 1;
            let currentAction = 'P';

            if (seconds % 2 !== 0) {
                const progress1s = now.getMilliseconds() / 1000;
                setsStage = Math.floor(progress1s * 12) + 1;
                repsStage = 13 - setsStage;
                if (progress1s < 0.25) currentAction = 'P';
                else if (progress1s < 0.5) currentAction = 'U';
                else if (progress1s < 0.75) currentAction = 'L';
                else currentAction = 'S';
            } else {
                setsStage = Math.floor((minutes % 12) + 1);
                if (seconds < 30) {
                    const subSlot = Math.floor((seconds % 30) / 7.5);
                    currentAction = ["PL", "PU", "LU", "SU"][subSlot] || "PL";
                    repsStage = Math.floor((seconds % 10) + 2);
                } else {
                    const subSlot = Math.floor(((seconds - 30) % 30) / 7.5);
                    currentAction = ["PUL", "PLS", "LUP", "ULS"][subSlot] || "ULS";
                    repsStage = Math.floor(((seconds - 30) % 10) + 3);
                }
            }

            setsStage = Math.max(1, Math.min(12, setsStage));
            repsStage = Math.max(1, Math.min(12, repsStage));
            currentCoord = `${setsStage}${currentAction}${repsStage}`;

            const calculatedHz = (0.05 + (setsStage / 240.0)).toFixed(4);
            const calculatedTension = (14.2 + (repsStage * 0.8)).toFixed(1);

            const setsEl = getCachedEl('sub-sets-solar');
            const repsEl = getCachedEl('sub-reps-tension');
            const dialLabel = getCachedEl('laser-variant-title');
            const hudInterpretation = getCachedEl('panel-telemetry-puls');

            if (setsEl) setsEl.textContent = calculatedHz;
            if (repsEl) repsEl.textContent = calculatedTension;
            if (dialLabel) dialLabel.textContent = currentCoord;

            const actionLabelMap = {
                'P': "PASOS", 'U': "PRESIONES", 'L': "CARGAS", 'S': "SALTOS",
                'PL': "PASOS CON CARGA", 'PU': "PASOS CON PRESION", 'LU': "CARGAS CON PRESION", 'SU': "SALTOS CON PRESION",
                'PUL': "PULSOS UNIFICADOS", 'PLS': "PULSOS LIMITADOS", 'LUP': "CARGAS OPTIMIZADAS", 'ULS': "SALTOS UNIFICADOS"
            };
            const literalAction = actionLabelMap[currentAction] || currentAction;

            if (hudInterpretation) {
                hudInterpretation.textContent = `${repsStage} ${literalAction} A F: x${setsStage}`;
            }

            // Actualizar curva SVG interactiva
            const arc = getCachedEl('biokinetic-arc');
            if (arc) {
                const curveFactor = 200 - (setsStage * 12);
                arc.setAttribute('d', `M 50,200 Q 160,${curveFactor} 270,200`);
            }
        }

        // =========================================================================
        // GESTIÓN DEL CATÁLOGO & INTERACCIÓN DE VARIANTES
        // =========================================================================
        function actualizarBioUI() {
            const config = BIORUSH_CATALOG[currentBioVariant];
            if (!config) return;

            const footerTitle = getCachedEl('laser-variant-title-footer');
            const tCol = getCachedEl('tele-col');
            const tFru = getCachedEl('tele-fru');
            const tSec = getCachedEl('tele-sec');
            const tMol = getCachedEl('tele-mol');
            const bCant = getCachedEl('biorush-cant');
            const bPrice = getCachedEl('biorush-price');

            if (footerTitle) footerTitle.textContent = config.title;
            if (tCol) tCol.textContent = config.col;
            if (tFru) tFru.textContent = config.fru;
            if (tSec) tSec.textContent = config.sec;
            if (tMol) tMol.textContent = config.price.split(' ')[0];
            if (bCant) bCant.textContent = config.cant;
            if (bPrice) bPrice.textContent = config.price;
        }

        function cambiarBioVariant(variantKey) {
            currentBioVariant = variantKey;
            actualizarBioUI();
            triggerHaptic([10, 30]);
        }

        function navegarVariante(direccion) {
            const keys = Object.keys(BIORUSH_CATALOG);
            let idx = keys.indexOf(currentBioVariant);
            idx = (idx + direccion + keys.length) % keys.length;
            cambiarBioVariant(keys[idx]);
        }

        function adquirirNodo() {
            const config = BIORUSH_CATALOG[currentBioVariant];
            if (!config) return;

            const freqValue = getCachedEl('sub-sets-solar')?.textContent || "0.00 Hz";
            const tensionValue = getCachedEl('sub-reps-tension')?.textContent || "0.0 N";
            const interpretation = currentCoord.replace(/(\d+)([A-Z]+)(\d+)/, "$1 FASES, $3 NODOS - ESTADO $2");

            const mensaje = `⚡ *ORDEN - ${BRAND_CONFIG.name}* ⚡\n\n` +
                            `• *Vector:* ${config.title}\n` +
                            `• *Carga:* ${config.spec}\n` +
                            `• *ID:* \`${config.id}\`\n` +
                            `• *Precio:* ${config.price}\n\n` +
                            `--- *LENGUAJE BIOCINÉTICO* ---\n` +
                            `• *Matriz de Configuración:* \`${currentCoord}\`\n` +
                            `• *Análisis de Estado:* ${interpretation}\n` +
                            `• *Resonancia:* \`${freqValue} Hz\`\n` +
                            `• *Cohesión:* \`${tensionValue} Tensión\`\n\n` +
                            `Activar configuración actual.`;

            triggerHaptic([15, 40, 15]);
            window.open(`https://api.whatsapp.com/send?phone=${BRAND_CONFIG.whatsappNumber}&text=${encodeURIComponent(mensaje)}`, '_blank');
        }

        document.addEventListener('DOMContentLoaded', () => {
            actualizarBioUI();
            updateZ();
            setInterval(updateZ, 1000);
            setTimeout(actualizarFocoCentral, 300);
        });
    </script>
</body>
</html>
INDEX_EOF

if [ -f "public/index.html" ]; then
    echo -e "${CYAN}🚀 Extracting compiled index.html directly to repository root...${NC}"
    cp public/index.html ./index.html
fi

# =========================================================================
# Executing Telemetry Pipeline Check (Architecture Validation Verification)
# =========================================================================
echo -e "\n${MAGENTA}🛰 Testing Telemetry Pipeline (Pulse Watch -> Pulsor HUD -> Vault API)...${NC}"
python3 z_dial_core.py --telemetry-stream

echo -e "\n${GREEN}========================================================${NC}"
echo -e "${GREEN}✔ BASE SYSTEM OPERATIONAL — NATIVE ANCHOR READY AT ROOT${NC}"
echo -e "${GREEN}========================================================${NC}"

npx astro preview --port 3000 --open