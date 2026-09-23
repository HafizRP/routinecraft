 # RoutineCraft — Comprehensive Feature Specifications & Science Matrix

RoutineCraft is a production-grade, daily circadian energy and sleep architecture operating system built on Go 1.22+, Chi Router, PostgreSQL 16, HTMX, Tailwind CSS, DaisyUI, and Hermes Native AI Scheduler.

---

## 1. SCIENTIFIC FOUNDATION & CHRONOBIOLOGY ENGINE

### 1.1 SCN Photobiology & ipRGC Solar Light Entrainment
- **Retinohypothalamic Tract (RHT)**: Intrinsically photosensitive retinal ganglion cells (ipRGCs) express the photopigment melanopsin, with peak spectral sensitivity at $460 - 480\text{ nm}$ (blue-cyan spectrum). Neural projections travel directly from the retina to the suprachiasmatic nucleus (SCN), the master circadian pacemaker in the anterior hypothalamus.
- **Biochemical Cascade**:
  - Light stimulation suppresses pineal melatonin secretion immediately.
  - Provokes the Cortisol Awakening Response (CAR), raising systemic cortisol by $50 - 75\%$ within $30 - 45\text{ minutes}$ post-waking.
  - Synchronizes peripheral clocks across liver, kidney, skeletal muscle, and cardiovascular tissue.
  - Sets a biochemical timer: endogenous pineal melatonin synthesis initiates approximately $12 - 14\text{ hours}$ after phase 0 light entrainment.
- **Lux Environmental Exposure Protocols**:
  - **Bright Sunlight ($> 10,000\text{ lux}$)**: $10 - 15\text{ minutes}$ direct exposure without sunglasses (eyeglasses or contact lenses permitted).
  - **Overcast / Cloudy Sky ($1,000 - 5,000\text{ lux}$)**: $20 - 30\text{ minutes}$ continuous exposure outdoors.
  - **Dense Cloud / Rain ($< 1,000\text{ lux}$)**: $30 - 60\text{ minutes}$ outdoor exposure.
  - **Indoor Worker / Night Shift Alternate**: $10,000\text{ lux}$ full-spectrum SAD light therapy box placed at eye level, angled at $45^\circ$, $40 - 60\text{ cm}$ away for $20 - 30\text{ minutes}$.

### 1.2 Chrono-Pharmacology & Caffeine Pharmacokinetics
- **Adenosine Receptor Dynamics**:
  - Cellular adenosine accumulates continuously during wakefulness via ATP hydrolysis, binding to purinergic $A_1$ (inhibitory) and $A_{2A}$ (excitatory on sleep-active GABA neurons in the VLPO) receptors to generate homeostatic sleep pressure.
  - Caffeine is a competitive, non-selective adenosine receptor antagonist. Consuming caffeine while morning adenosine levels remain elevated fails to clear adenosine; once caffeine metabolizes, displaced adenosine floods vacant receptors, inducing the classic "afternoon crash" ($14:00 - 16:00$).
  - **The 90-120 Minute Delay Rule**: Delaying the initial caffeine dose $90 - 120\text{ minutes}$ post-waking permits the cortisol awakening response to clear nocturnal adenosine residue naturally, establishing stable diurnal energy.
- **Exponential Half-Life Clearance Equation**:
  $$C(t) = C_0 \times 0.5^{(\Delta t / t_{1/2})}$$
  where:
  - $C_0$: Ingested caffeine dose ($\text{mg}$).
  - $\Delta t$: Elapsed time in hours since consumption.
  - $t_{1/2}$: Human mean hepatic cytochrome P450 1A2 (CYP1A2) elimination half-life ($5.5\text{ hours}$).
- **Strict Caffeine Cutoff Threshold**:
  $$T_{\text{cutoff}} = T_{\text{bed}} - 9.5\text{ hours}$$
- **Bedtime Residual Impact Stratification**:
  - **Safe Deep Sleep Zone ($< 25\text{ mg}$)**: 🟢 Minimal slow-wave sleep (SWS) disruption; stage 3/4 non-REM delta wave power preserved.
  - **Mild SWS Fragmentation Warning ($25 - 50\text{ mg}$)**: 🟡 Measurable delta-power attenuation; micro-arousals increase; subjective sleep fragmentation reported.
  - **Severe SWS Suppression Warning ($> 50\text{ mg}$)**: 🔴 Deep non-REM slow-wave sleep truncated by up to $30 - 45\%$; growth hormone and neuro-lymphatic glymphatic clearance compromised.

### 1.3 Circadian Alignment Index (CAI, 0 - 100)
A deterministic multi-factor biometric scoring engine evaluating daily behavioral compliance with circadian biological imperatives:

1. **Sleep Duration Sub-Score ($S_1$, Max 35 Pts)**:
   - Target restorative baseline: $8.0\text{ hours}$ (restorative window $7.0 - 9.0\text{h}$).
   $$S_1 = 35 \times \max\left(0, 1 - \frac{|H - 8.0|}{2.0}\right)$$
   where $H$ is total sleep duration in decimal hours. $H < 6.0\text{h}$ or $H > 10.0\text{h}$ scales towards zero.
2. **Morning Sunlight Exposure Sub-Score ($S_2$, Max 25 Pts)**:
   - Optimal outdoor exposure threshold: $\ge 20\text{ minutes}$.
   $$S_2 = 25 \times \min\left(1.0, \frac{M}{20.0}\right)$$
   where $M$ is sunlight duration in minutes within $60\text{ minutes}$ of waking.
3. **Wake Schedule Regularity Sub-Score ($S_3$, Max 20 Pts)**:
   - Evaluates variance between actual wake time ($W_{\text{actual}}$) and target chronotype wake schedule ($W_{\text{target}}$):
   $$S_3 = 20 \times \max\left(0, 1 - \frac{|W_{\text{actual}} - W_{\text{target}}|}{60}\right)$$
   where difference is in absolute minutes. A delta of $\le 15\text{ mins}$ yields $\ge 15.0\text{ pts}$; variance $\ge 60\text{ mins}$ scores 0.
4. **Perceived Sleep Quality Sub-Score ($S_4$, Max 10 Pts)**:
   - Subjective restorative rating on a 1-10 Likert scale ($Q$):
   $$S_4 = 10 \times \frac{Q}{10.0}$$
5. **Caffeine Cutoff Discipline Sub-Score ($S_5$, Max 10 Pts)**:
   - Evaluates residual caffeine at target bedtime ($R$ in $\text{mg}$):
   $$S_5 = \begin{cases} 10.0 & \text{if } R \le 25.0\text{ mg} \\ 10 \times \max\left(0, 1 - \frac{R - 25.0}{75.0}\right) & \text{if } R > 25.0\text{ mg} \end{cases}$$
   Residuals $\ge 100\text{ mg}$ score 0 pts.

- **Composite Alignment Index Formula**:
  $$\text{CAI} = S_1 + S_2 + S_3 + S_4 + S_5$$
- **Clinical Alignment Stratification**:
  - `90.0 - 100.0`: **Peak Circadian Flow** (Complete master/peripheral clock synchrony).
  - `80.0 - 89.9`: **High Synchrony** (Robust restorative sleep architecture, minimal phase drift).
  - `65.0 - 79.9`: **Fair Alignment** (Mild sub-clinical phase delay, moderate afternoon fatigue).
  - `50.0 - 64.9`: **Moderate Phase Lag** (Fragmented sleep architecture, elevated sleep inertia).
  - `< 50.0`: **Severe Misalignment** (Desynchrony risk, impaired glymphatic clearance, metabolic stress).

### 1.4 Sleep Regularity Index (SRI) & Social Jetlag
- **Sleep Debt Tracker**: Rolling 7-day cumulative sleep deficit compared to the user's calibrated daily restorative sleep target ($8.0\text{ hours}$ default):
  $$\text{SleepDebt} = \sum_{d=1}^{7} \max(0, \text{TargetHours}_d - \text{ActualHours}_d)$$
- **Social Jetlag Calculation**: Quantifies the biological phase shift induced by discrepancy between workday sleep schedules and weekend/free day sleep schedules:
  $$\Delta_{\text{MS}} = |\text{MSF}_{\text{sc}} - \text{MSW}|$$
  where $\text{MSW}$ is mid-sleep on workdays and $\text{MSF}_{\text{sc}}$ is sleep-debt corrected mid-sleep on free days:
  $$\text{MS} = T_{\text{bed}} + \frac{T_{\text{sleep}}}{2}$$
  Discrepancy $> 60\text{ minutes}$ triggers active clinical warnings regarding metabolic dysregulation and neurocognitive drag.

### 1.5 Autonomic Recovery: NSDR & Physiological Sigh
- **Non-Sleep Deep Rest (NSDR / Yoga Nidra)**:
  - 10-minute and 20-minute guided protocols inducing transition from beta ($13-30\text{ Hz}$) to alpha ($8-12\text{ Hz}$) and theta ($4-8\text{ Hz}$) electroencephalogram (EEG) brainwave states.
  - Replenishes striatal dopamine reserves and mitigates the homeostatic circadian dip ($13:00 - 15:00$) without inducing sleep inertia.
- **Physiological Sigh (Cyclic Hyperventilation / Prolonged Exhalation)**:
  - Dual sequential nasal inhalations followed by an extended, passive oral exhalation ($1:2$ or $1:3$ ratio).
  - Re-inflates collapsed pulmonary alveoli, offloads systemic carbon dioxide ($CO_2$), and stimulates the vagus nerve to slow heart rate via parasympathetic activation.

---

## 2. THE 11 CIRCADIAN PHASE WINDOWS (DYNAMIC ENGINE)

For any user wake time $T_{\text{wake}}$, the system dynamically computes 11 biological phase windows:

| Phase # | Phase Window Identifier | Relative Timing Formula | Primary Biological Driver | Clinical Directives & Activity |
|---|---|---|---|---|
| **P1** | **Cortisol Awakening & Solar Lux** | $T_{\text{wake}} \to T_{\text{wake}} + 45\text{m}$ | SCN light reception via ipRGCs, CAR elevation | Direct outdoor sunlight exposure ($> 10,000\text{ lux}$), hydrate with $500\text{ml}$ water + electrolytes. |
| **P2** | **Adenosine Clearance Buffer** | $T_{\text{wake}} + 45\text{m} \to T_{\text{wake}} + 90\text{m}$ | Endogenous adenosine clearance via CAR | Zero caffeine. Gentle movement or morning walk. Cold shower or thermal contrast. |
| **P3** | **Optimal Caffeine Ingestion** | $T_{\text{wake}} + 90\text{m} \to T_{\text{wake}} + 150\text{m}$ | Receptor vacancy peak, dopamine sensitization | Primary coffee/tea ingestion window ($100 - 200\text{mg}$). Maximizes alertness without afternoon crash. |
| **P4** | **Primary Linear Deep Work** | $T_{\text{wake}} + 2.0\text{h} \to T_{\text{wake}} + 4.5\text{h}$ | Prefrontal cortex dopamine & acetylcholine peak | High-cognitive demand tasks, analytical work, coding, complex strategic synthesis. |
| **P5** | **Postprandial Circadian Dip** | $T_{\text{wake}} + 6.0\text{h} \to T_{\text{wake}} + 7.5\text{h}$ | Core temperature drop, minor circadian trough | Light low-glycemic lunch, $10 - 20\text{ min}$ NSDR or meditation reset, outdoor walk. |
| **P6** | **Secondary Creative Focus** | $T_{\text{wake}} + 7.5\text{h} \to T_{\text{wake}} + 9.5\text{h}$ | Serotonergic recovery, secondary alertness peak | Brainstorming, architectural design, divergent thinking, collaborative meetings. |
| **P7** | **Absolute Caffeine Curfew** | $T_{\text{bed}} - 9.5\text{h}$ (Strict) | Hepatic CYP1A2 clearance countdown | Zero caffeine consumption. Transition to water, herbal tea, or decaf. |
| **P8** | **Cardiovascular & Strength Peak** | $T_{\text{wake}} + 9.5\text{h} \to T_{\text{wake}} + 11.5\text{h}$ | Core body temperature peak, muscle protein synthesis | Resistance training, VO2max cardio, sports. Optimal joint mobility and reaction times. |
| **P9** | **Solar Sunset & Melatonin Prep** | $T_{\text{bed}} - 3.0\text{h} \to T_{\text{bed}} - 2.0\text{h}$ | ipRGC low-solar-angle sunset signals | View sunset light to protect against evening blue light sensitivity; dinner completion. |
| **P10** | **Screen Curfew & Dim Lux** | $T_{\text{bed}} - 90\text{m} \to T_{\text{bed}}$ | Pineal gland uninhibited melatonin synthesis | Dim indoor lights to floor level ($< 10\text{ lux}$), red/amber light, blue-blockers, warm bath. |
| **P11** | **Delta Wave & Glymphatic Window** | $T_{\text{bed}} \to T_{\text{wake}}$ | Slow-wave non-REM delta oscillation, CSF flow | Pitch-black room ($< 0.1\text{ lux}$), cool ambient temp ($18^\circ\text{C} / 65^\circ\text{F}$), deep restorative sleep. |

---

## 3. 5 CHRONOTYPE PROTOCOL ARCHITECTURES

### 3.1 Early Lark (`EARLY_LARK`)
- **Target Sleep Window**: $21:30 - 22:30 \to 05:00 - 06:00$ ($7.5 - 8.5\text{h}$).
- **Morning Solar Exposure**: $05:15 - 05:45$ ($15 - 20\text{ mins}$ sunlight).
- **Caffeine Schedule**: First dose $06:45 - 07:30$. Strict cutoff: $12:00\text{ PM}$. Max daily limit: $250\text{mg}$.
- **Cognitive Peak Blocks**: Deep Work Block 1: $07:00 - 10:30$. Block 2: $13:30 - 15:30$.
- **Exercise Window**: $16:00 - 17:30$.
- **Evening Curfew**: Dim lighting at $20:00$, screens off at $20:45$.

### 3.2 Standard Diurnal (`STANDARD_DIURNAL`)
- **Target Sleep Window**: $23:00 \to 07:00$ ($8.0\text{h}$).
- **Morning Solar Exposure**: $07:15 - 07:45$ ($15 - 25\text{ mins}$ sunlight).
- **Caffeine Schedule**: First dose $08:30 - 09:15$. Strict cutoff: $13:30\text{ PM}$. Max daily limit: $300\text{mg}$.
- **Cognitive Peak Blocks**: Deep Work Block 1: $09:30 - 12:30$. Block 2: $15:00 - 17:00$.
- **Exercise Window**: $17:30 - 18:45$.
- **Evening Curfew**: Dim lighting at $21:30$, screens off at $22:15$.

### 3.3 Late Owl (`LATE_OWL`)
- **Target Sleep Window**: $01:00 \to 09:00$ ($8.0\text{h}$).
- **Morning Solar Exposure**: $09:15 - 09:45$ ($20 - 30\text{ mins}$ high-intensity sunlight).
- **Caffeine Schedule**: First dose $10:30 - 11:15$. Strict cutoff: $15:30\text{ PM}$. Max daily limit: $250\text{mg}$.
- **Cognitive Peak Blocks**: Deep Work Block 1: $12:30 - 16:30$. Block 2: $20:00 - 22:30$ (unique late-night creative flow).
- **Exercise Window**: $18:00 - 19:30$.
- **Evening Curfew**: Dim lighting at $23:30$, amber glasses / screens off at $00:15$.

### 3.4 Shift Worker (`SHIFT_WORKER`)
- **Target Sleep Window**: $08:30 - 16:30$ (Daytime inverted sleep) or rotational blocks.
- **Pre-Sleep Photoprotection**: 99% blue-blocking amber glasses worn from end of shift through commute home; bedroom light $< 1\text{ lux}$ with blackout blinds.
- **Wake Exposure**: $10,000\text{ lux}$ artificial light box immediately upon waking ($16:30 - 17:15$).
- **Caffeine Schedule**: Strategic bolus at shift onset ($22:00$), micro-dosing ($50\text{mg}$) until $01:00$. Strict cutoff: $03:00\text{ AM}$ (5.5h before day sleep).
- **Recovery Directives**: Split sleep protection with $30\text{ min}$ mid-shift NSDR.

### 3.5 Burnout Recovery (`BURNOUT_RECOVERY`)
- **Target Sleep Window**: $21:30 \to 07:00$ (Extended restorative $9.5\text{h}$ therapeutic window).
- **Morning Protocol**: Gentle indirect outdoor sunlight ($15 - 20\text{ mins}$), no cold exposure shock, parasympathetic walk.
- **Caffeine Schedule**: Complete caffeine abstinence or strict limit $\le 50\text{mg}$ (green tea only), cutoff: $10:30\text{ AM}$.
- **Restorative Directives**: Mandatory $20\text{ min}$ midday NSDR at $13:00$, adrenal recovery herbs, zero vigorous cardiovascular exercise post-$17:00$.

---

## 4. DUAL INTERFACE ARCHITECTURE & APPLICATION MATRIX

### 4.1 Client Circadian Portal (C1 - C8 + Circadian Error Views)

#### C1: Landing & Circadian Science Overview (`GET /`)
- **Hero Unit**: Headline ("Master Your Biology: The Circadian Architecture OS"), subheadline, value props, dual CTAs (`Start Calibration` -> `/register`, `Sign In` -> `/login`).
- **Interactive Wake-Time Demo Slider**: Client-side interactive slider ($05:00 - 10:00$). Dragging dynamically updates an SVG 24-hour visual dial showing all 11 phase windows in real-time without requiring an account.
- **Core Science Pillars**: Deep explanations of ipRGC photobiology, adenosine clearance, caffeine decay equations, and sleep debt mechanics.
- **Stanford / Huberman / Salk Verification Citations**: Literature references backing circadian alignment and health longevity.

#### C2: Authentication & Goal Calibration (`GET /login`, `GET /register`)
- **Tabbed Auth Layout**: Switch seamlessly between Login and Register.
- **Registration Form (`POST /api/v1/auth/register`)**:
  - Full Name, Email, Password with interactive strength indicator (Bcrypt cost 12).
  - Chronotype selector chips with descriptive icons.
  - Typical wake time ($07:00$) and bed time ($23:00$) pickers.
  - Baseline consistency slider ($20\% - 100\%$) and target goal slider ($50\% - 100\%$).
- **Login Form (`POST /api/v1/auth/login`)**:
  - Email & password authentication with rate-limiting protection ($5\text{ req/min}$).
  - "Remember Me" session toggle (`HttpOnly`, `SameSite=Lax`, `30-day` duration).
  - **Quick Demo Login Button**: One-click authentication as pre-seeded client user `Elena Vance` (`user@routinecraft.test`).

#### C3: Circadian Command Center Dashboard (`GET /dashboard`)
- **User Header**: Personalized greeting, chronotype pill, and flame streak badge (`🔥 7-Day Routine Streak!`).
- **Dynamic SVG Radial Circadian Alignment Gauge**:
  - Semi-circular radial gauge rendering 5 distinct clinical zones (<50, 50-64, 65-79, 80-89, 90-100).
  - Smooth animated SVG needle pointing to current CAI score.
  - Breakdown drawer showing all 5 constituent sub-scores ($S_1$ through $S_5$).
- **24-Hour Visual Circadian Phase Clock (SVG)**:
  - Concentric 24-hour dial displaying current time indicator needle and highlighted active phase window.
- **Daily Protocols Checklist (HTMX)**:
  - Interactive checkboxes for Morning Lux, 90m Caffeine Delay, Hydration, Midday Walk, Screen Curfew.
  - Toggle triggers `POST /api/v1/recommendations/progress` with instant out-of-band HTML swap.
- **Hydration Tracker Widget**:
  - 8 interactive water glass icons with visual fill states.
  - Increment/decrement buttons triggering `POST /api/v1/recommendations/hydration`.
- **Quick Sleep Log Modal**:
  - Form capturing Bedtime, Wake Time, Sunlight minutes, Sleep Quality (1-10), Energy (1-10).
  - Live preview badge calculating predicted CAI score via `POST /api/v1/routine/preview`.
  - Submits to `POST /api/v1/routine/log` with instant dashboard re-render.

#### C4: Routine History & Visual Trends (`GET /history`)
- **Dual-Axis SVG Sleep & Score Trend Chart**:
  - Bar elements for sleep duration ($1 - 12\text{ hours}$) combined with overlaid spline polyline for CAI score ($0 - 100$).
- **Biometric Summary Cards**:
  - 7-day cumulative sleep debt card with actionable reduction advice.
  - Social jetlag indicator ($\Delta_{\text{MS}}$ in minutes) with status chip.
- **Filter Controls**: Time range selector ($7\text{ Days}$, $30\text{ Days}$, $90\text{ Days}$, $\text{All}$).
- **Chronological Logs Table**:
  - Date, Bedtime, Wake Time, Duration, Sunlight Lux, Sleep Quality, CAI Score, Category Badge.
  - Inline delete button with modal confirmation: `hx-delete="/api/v1/routine/{id}"` with smooth row removal.
- **Export Capabilities**:
  - CSV format download: `GET /api/v1/routine/export?format=csv`.
  - JSON format download: `GET /api/v1/routine/export?format=json`.

#### C5: Chrono-Pharmacology Caffeine & Adenosine Hub (`GET /caffeine`)
- **Mathematical Half-Life Decay Curve (SVG)**:
  - Dynamic exponential plot showing caffeine concentration ($\text{mg}$) decaying from consumption time through target bedtime.
- **Bedtime Impact Safety Zone Gauge**:
  - Visual color-coded gauge displaying estimated residual caffeine at bedtime:
    - `< 25 mg`: 🟢 Safe Restorative SWS Zone.
    - `25 - 50 mg`: 🟡 Mild SWS Fragmentation Alert.
    - `> 50 mg`: 🔴 Severe SWS Suppression Hazard.
- **Quick Beverage Logging Matrix**:
  - One-tap logger cards: Single Espresso ($64\text{mg}$), Double Espresso ($128\text{mg}$), Drip Coffee ($140\text{mg}$), Matcha Green Tea ($35\text{mg}$), Cold Brew ($200\text{mg}$), Energy Drink ($160\text{mg}$), Custom Dose.
- **Real-Time Countdown Timer**:
  - Live visual countdown to today's absolute caffeine curfew threshold ($T_{\text{bed}} - 9.5\text{ hours}$).

#### C6: Protocols & Recovery Lab (`/protocols`)
- **Chronotype Directives Card**: Detailed morning, afternoon, and evening directives customized to user chronotype.
- **Environmental Weather Adaptation Switcher (HTMX)**:
  - Interactive weather selector: `☀️ Sunny` ($10-15\text{m}$), `⛅ Overcast` ($20-30\text{m}$), `🌧️ Rainy` ($30-60\text{m}$), `🏢 Indoor Worker` ($10,000\text{ lux lamp}$).
  - Triggers `GET /api/v1/recommendations/swap?weather={mode}` swapping protocol cards instantly.
- **Non-Sleep Deep Rest (NSDR) Player**:
  - Integrated 10-minute and 20-minute audio breathwork guide with visual pulse pacer and complete button (`POST /api/v1/recommendations/nsdr-complete`).
- **Physiological Sigh Breathwork Pacer**:
  - Visual expanding/contracting circle directing 2 sequential nasal inhalations and extended mouth exhalation.

#### C7: Milestone Gamification Trophy Room (`/achievements`)
- **12 Clinical Milestone Badges Grid**:
  - Interactive badge cards with unlocked (gold/emerald) and locked (grayscale/locked icon) states.
  - Shows badge name, clinical criteria, progress percentage bar, and unlocked timestamp.
  - Detailed modal view explaining the biological significance of each milestone.

#### C8: Profile, Diagnostic MEQ Quiz & Security (`/profile`)
- **Chronotype Settings**: Visual selector for switching chronotype with immediate recommendation recalculation.
- **5-Question Morningness-Eveningness Questionnaire (MEQ) Mini-Quiz**:
  - Interactive diagnostic quiz scoring user circadian tendency and recommending the optimal chronotype.
- **Consistency Target Sliders**: Update baseline consistency and target goal consistency.
- **Habits Checklist Editor**: Multi-select habit tags (e.g. `Morning Walk`, `Cold Shower`, `Magnesium L-Threonate`).
- **Password & Security Management**: Change password form verifying old password with Bcrypt hashing.
- **Session Termination**: Instant logout button invalidating cookies (`POST /api/v1/auth/logout`).

#### Circadian Error Views
- `errors/404.html`: "Circadian Phase Not Found" with link returning to Command Center.
- `errors/403.html`: "Circadian Access Forbidden" (Admin privilege required).
- `errors/500.html`: "Circadian Desynchrony Encountered" with graceful recovery button.

---

### 4.2 Admin Backoffice Console (A1 - A7)

#### A1: Executive Overview & KPI Dashboard (`GET /admin`)
- **6 Executive KPI Metric Cards**:
  1. Total Registered Users.
  2. Active Users Today (logged routine within 24h).
  3. Platform Average Circadian Alignment Index (CAI).
  4. Sleep Duration Compliance Rate ($\% \ge 7.0\text{h}$).
  5. Hermes Ingestion Sync Health (`HEALTHY` / `DESYNC`).
  6. Database Connection Pool Health & Active Connections.
- **Chronotype Distribution Bar Chart**: SVG bar chart displaying user demographic split across all 5 chronotypes.
- **Recent Platform Audit Activity**: Live feed of recent registrations, sync runs, and system alerts.

#### A2: Daily Circadian Protocols Manager (`GET /admin/plans`)
- **Protocol Master Grid**: Searchable table of all daily chronotype plans stored in `daily_circadian_plans`.
- **Chronotype Filter**: Filter plans by date range and chronotype.
- **Specialist Protocol Override Modal**:
  - Admin interface allowing clinical specialists to manually override morning, caffeine, or evening protocols.
  - Submits `POST /admin/plans/{id}/override` with JSON validation.
- **JSON Payload Inspector**: Collapsible viewer displaying raw JSONB protocol structures.

#### A3: User Directory Console (`GET /admin/users`)
- **User Management Table**:
  - Full Name, Email, Role (`CLIENT` / `ADMIN`), Chronotype, Current Streak, CAI Average, Status (`ACTIVE` / `SUSPENDED`), Registration Date.
- **Directory Search & Filter**: Search by name/email; filter by chronotype, role, and active status.
- **Inline Status Toggle (HTMX)**:
  - `POST /admin/users/{id}/toggle-status` instantly activates or deactivates accounts with badge update.
- **Direct User Dossier Link**: One-click navigation to user inspection view.
- **Directory CSV Export**: `GET /admin/users/export?format=csv`.

#### A4: Dedicated User Inspection Dossier (`GET /admin/users/{id}`)
- **User Biometric Dossier**:
  - Full personal metadata, wake/bed targets, consistency goals, streak records.
- **14-Day Routine Logs Inspector**: Comprehensive chronological table of routine entries, sleep durations, and CAI scores.
- **Caffeine Ingestion History**: Detailed log of recent caffeine items, timestamps, and estimated bedtime residuals.
- **Earned Milestone Badges**: Grid of all unlocked badges with unlock timestamps.
- **Individual SRI & Social Jetlag Scorecard**: Clinical calculation of user's personal social jetlag variance.

#### A5: Platform-wide Chronobiology Analytics (`GET /admin/analytics`)
- **Platform SRI Distribution Histogram**: Visual SVG histogram showing frequency of sleep regularity across the user base.
- **Day-of-Week Compliance Trend**: SVG chart comparing weekday vs. weekend alignment scores, visualizing systemic social jetlag.
- **3-Pillar Compliance Funnel**:
  1. Step 1: Morning Sunlight Compliance ($\ge 15\text{m}$).
  2. Step 2: Caffeine Cutoff Compliance ($0\text{mg}$ past cutoff).
  3. Step 3: Bedtime Regularity Compliance ($\pm 30\text{m}$ of target).

#### A6: Hermes Cron & Direct DB Sync Audit Center (`GET /admin/sync-logs`)
- **Sync Audit Log Table**:
  - Sync Date, Status (`SUCCESS` / `FAILED`), Trigger Type (`CRON` / `MANUAL`), Categories Updated ($5/5$), Duration ($ms$), Error Details.
- **Quarantine Trace Inspector**:
  - Modal displaying rejected payloads, schema validation errors, and `jq` trace outputs.
- **Manual On-Demand Sync Trigger (HTMX)**:
  - "Trigger Sync Now" button executing `POST /admin/sync/trigger`, showing live spinner and updating table rows upon completion.

#### A7: System Health, Connection Pool & Maintenance (`GET /admin/system`)
- **PostgreSQL Connection Pool Monitor**:
  - Live stats: Max Connections ($25$), Min Connections ($5$), Total Open, In-Use, Idle, Health-Check Period ($1\text{m}$).
- **Container Environment Monitor**:
  - Verification of non-root runner UID ($10001$), Host Port allocations (DB `5438`, App `8085`), Go runtime version (`1.22+`).
- **Database Backup Management**:
  - Backup history table with file size, creation timestamp, and download link.
  - "Run Backup Now" button executing `POST /admin/system/backup` (generates gzip-compressed `.sql.gz`).

---

## 5. REUSABLE BIOMETRIC & ADMINISTRATIVE UI COMPONENTS (11 TEMPLATES)

All components are located in `internal/templates/components/`:

1. **`alignment_gauge.html`**: Dynamic SVG semi-circular speedometer gauge rendering 5 distinct color bands, animated needle indicator, and score popover breakdown.
2. **`circadian_timeline.html`**: 24-hour visual dial or horizontal phase timeline rendering all 11 circadian windows with real-time current position indicator needle.
3. **`caffeine_tracker.html`**: Mathematical exponential decay curve chart ($t_{1/2} = 5.5\text{h}$) with dynamic cutoff countdown clock and bedtime residual danger indicator.
4. **`sleep_debt_card.html`**: 7-day cumulative sleep debt visualization comparing actual sleep vs. target $8.0\text{h}$ restorative baseline with recovery recommendations.
5. **`goal_progress.html`**: Visual progress bar comparing current routine consistency percentage against target calibrated goal.
6. **`morning_card.html`**: Protocol card displaying solar lux target, duration requirement, and eye-level exposure rules tailored to chronotype.
7. **`evening_card.html`**: Protocol card displaying photopic light curfew times, bedroom lux limits ($< 10\text{ lux}$), and wind-down practices.
8. **`nsdr_player.html`**: Interactive audio/visual pacer widget for 10-minute and 20-minute Non-Sleep Deep Rest restorative sessions.
9. **`achievement_badge.html`**: Modular badge component rendering icon, title, description, progress percentage bar, and locked/unlocked visual states.
10. **`admin_stat_card.html`**: Executive KPI metric card with icon, headline number, percentage delta, and sparkline trend graph.
11. **`toast.html`**: Floating HTMX notification alert for success confirmations, error messages, and validation warnings.

---

## 6. GAMIFICATION ENGINE: 12 CLINICAL MILESTONE BADGES

Every badge represents a verified chronobiological behavioral milestone stored in `user_achievements`:

| Badge ID | Badge Title | Tier | Icon | Biological Trigger Condition | Clinical Significance |
|---|---|---|---|---|---|
| `FIRST_DAWN` | First Dawn | Bronze | 🌅 | User logs their first morning sunlight exposure session ($\ge 10\text{m}$). | SCN circadian clock initial calibration. |
| `ADENOSINE_DEFENDER` | Adenosine Defender | Silver | ☕ | User delays first caffeine intake $\ge 90\text{m}$ post-waking. | Natural adenosine clearance; prevents afternoon crash. |
| `CAFFEINE_CURFEW` | Curfew Keeper | Silver | 🛑 | Zero caffeine logged within $9.5\text{ hours}$ of bedtime. | Unbroken slow-wave delta sleep protection. |
| `SWS_PROTECTOR` | Deep Sleep Guardian | Gold | 🛡️ | Bedtime residual caffeine $< 25\text{mg}$ for 3 consecutive days. | Optimal non-REM stage 3/4 delta wave power. |
| `SUNLIGHT_CHAMPION` | Lux Maximizer | Gold | ☀️ | Accumulated $\ge 150\text{ minutes}$ of morning lux exposure across 7 days. | Robust cortisol awakening response and phase anchoring. |
| `CIRCADIAN_ALIGNMENT_PRO` | Alignment Master | Gold | ⚡ | Achieve a Circadian Alignment Index (CAI) score $\ge 90.0$. | Complete master/peripheral clock synchronization. |
| `PERFECT_WEEK` | Unbroken Cadence | Gold | 📅 | Maintain a 7-day consecutive routine logging streak with $\text{CAI} \ge 80.0$. | Behavioral habit formation and circadian stabilization. |
| `CIRCADIAN_MASTER` | Chrono Sovereign | Platinum | 👑 | Maintain a 30-day consecutive streak with average $\text{CAI} \ge 80.0$. | Epigenetic circadian clock gene entrainment. |
| `NSDR_RECHARGER` | Neural Restorer | Silver | 🧘 | Complete 5 Non-Sleep Deep Rest (NSDR) or physiological sigh sessions. | Striatal dopamine replenishment and autonomic balancing. |
| `CHRONOTYPE_ALIGNMENT` | Chrono Synchrony | Silver | ⏰ | Wake within $\pm 15\text{ minutes}$ of chronotype target for 5 consecutive days. | Elimination of sleep inertia and circadian phase drift. |
| `SOCIAL_JETLAG_TAMER` | Jetlag Neutralizer | Gold | ✈️ | Weekend vs. workday mid-sleep difference ($\Delta_{\text{MS}}$) kept $< 30\text{m}$. | Prevention of metabolic and cardiovascular social jetlag. |
| `RESTORATIVE_SLEEP` | Somnos Perfection | Platinum | 🌙 | Log $\ge 8.0\text{ hours}$ of sleep with perceived quality rating $\ge 9/10$. | Optimal glymphatic neuro-clearance and muscle synthesis. |

---

## 7. COMPREHENSIVE DATABASE DATA ARCHITECTURE (7 TABLES)

The PostgreSQL 16 schema (`migrations/001_create_schema.sql`) implements 7 decoupled relational tables:

### 7.1 `users`
- `id`: `UUID PRIMARY KEY DEFAULT gen_random_uuid()`
- `email`: `VARCHAR(255) UNIQUE NOT NULL`
- `password_hash`: `VARCHAR(255) NOT NULL` (Bcrypt cost factor 12)
- `full_name`: `VARCHAR(100) NOT NULL`
- `role`: `VARCHAR(20) DEFAULT 'CLIENT' NOT NULL CHECK (role IN ('CLIENT', 'ADMIN'))`
- `chronotype`: `VARCHAR(30) DEFAULT 'STANDARD_DIURNAL' CHECK (chronotype IN ('EARLY_LARK', 'STANDARD_DIURNAL', 'LATE_OWL', 'SHIFT_WORKER', 'BURNOUT_RECOVERY'))`
- `typical_wake_time`: `TIME DEFAULT '07:00:00'`
- `typical_bed_time`: `TIME DEFAULT '23:00:00'`
- `starting_consistency_pct`: `NUMERIC(5,2) DEFAULT 50.0 CHECK (starting_consistency_pct >= 0.0 AND starting_consistency_pct <= 100.0)`
- `target_consistency_pct`: `NUMERIC(5,2) DEFAULT 90.0 CHECK (target_consistency_pct >= 0.0 AND target_consistency_pct <= 100.0)`
- `habits_checklist`: `TEXT[] DEFAULT '{}'`
- `current_streak`: `INT DEFAULT 0`
- `max_streak`: `INT DEFAULT 0`
- `last_activity_date`: `DATE`
- `is_active`: `BOOLEAN DEFAULT TRUE NOT NULL`
- `created_at`: `TIMESTAMPTZ DEFAULT NOW()`
- `updated_at`: `TIMESTAMPTZ DEFAULT NOW()`
- **Indexes**: `idx_users_role` on `role`, `idx_users_active` on `is_active`, `idx_users_email_lower` on `LOWER(email)`.

### 7.2 `routine_logs`
- `id`: `UUID PRIMARY KEY DEFAULT gen_random_uuid()`
- `user_id`: `UUID REFERENCES users(id) ON DELETE CASCADE`
- `bed_time`: `TIMESTAMPTZ NOT NULL`
- `wake_time`: `TIMESTAMPTZ NOT NULL`
- `sleep_duration_hours`: `NUMERIC(4,2) NOT NULL CHECK (sleep_duration_hours >= 1.0 AND sleep_duration_hours <= 18.0)`
- `sunlight_exposure_mins`: `INT DEFAULT 15 CHECK (sunlight_exposure_mins >= 0 AND sunlight_exposure_mins <= 240)`
- `sleep_quality_rating`: `INT CHECK (sleep_quality_rating >= 1 AND sleep_quality_rating <= 10)`
- `energy_rating`: `INT DEFAULT 7 CHECK (energy_rating >= 1 AND energy_rating <= 10)`
- `alignment_score`: `NUMERIC(4,1) NOT NULL CHECK (alignment_score >= 0.0 AND alignment_score <= 100.0)`
- `alignment_category`: `VARCHAR(30) NOT NULL`
- `notes`: `TEXT`
- `logged_at`: `TIMESTAMPTZ DEFAULT NOW()`
- **Indexes**: `idx_routine_logs_user_logged` on `(user_id, logged_at DESC)`.

### 7.3 `caffeine_logs`
- `id`: `UUID PRIMARY KEY DEFAULT gen_random_uuid()`
- `user_id`: `UUID REFERENCES users(id) ON DELETE CASCADE`
- `beverage_name`: `VARCHAR(100) NOT NULL`
- `caffeine_amount_mg`: `INT NOT NULL CHECK (caffeine_amount_mg >= 0 AND caffeine_amount_mg <= 1000)`
- `consumed_at`: `TIMESTAMPTZ NOT NULL DEFAULT NOW()`
- `estimated_bedtime_residual_mg`: `NUMERIC(5,1) DEFAULT 0.0`
- `created_at`: `TIMESTAMPTZ DEFAULT NOW()`
- **Indexes**: `idx_caffeine_logs_user_consumed` on `(user_id, consumed_at DESC)`.

### 7.4 `daily_circadian_plans`
- `id`: `UUID PRIMARY KEY DEFAULT gen_random_uuid()`
- `plan_date`: `DATE NOT NULL`
- `chronotype`: `VARCHAR(30) NOT NULL`
- `morning_protocol`: `JSONB NOT NULL`
- `caffeine_window`: `JSONB NOT NULL`
- `evening_winddown`: `JSONB NOT NULL`
- `substitutions`: `JSONB NOT NULL`
- `source_summary`: `TEXT`
- `is_overridden`: `BOOLEAN DEFAULT FALSE`
- `created_at`: `TIMESTAMPTZ DEFAULT NOW()`
- `updated_at`: `TIMESTAMPTZ DEFAULT NOW()`
- **Constraints & Indexes**: `uq_plan_date_chronotype UNIQUE(plan_date, chronotype)`, `idx_circadian_plans_cat_date` on `(chronotype, plan_date DESC)`.

### 7.5 `user_daily_progress`
- `id`: `UUID PRIMARY KEY DEFAULT gen_random_uuid()`
- `user_id`: `UUID REFERENCES users(id) ON DELETE CASCADE`
- `plan_id`: `UUID REFERENCES daily_circadian_plans(id) ON DELETE SET NULL`
- `progress_date`: `DATE NOT NULL`
- `protocols_completed`: `JSONB DEFAULT '[]'::jsonb`
- `evening_winddown_completed`: `BOOLEAN DEFAULT FALSE`
- `nsdr_completed`: `BOOLEAN DEFAULT FALSE`
- `water_glasses_count`: `INT DEFAULT 0 CHECK (water_glasses_count >= 0 AND water_glasses_count <= 20)`
- `water_intake_liters`: `NUMERIC(3,1) DEFAULT 0.0`
- `created_at`: `TIMESTAMPTZ DEFAULT NOW()`
- `updated_at`: `TIMESTAMPTZ DEFAULT NOW()`
- **Constraints & Indexes**: `uq_user_progress_date UNIQUE(user_id, progress_date)`.

### 7.6 `user_achievements`
- `id`: `UUID PRIMARY KEY DEFAULT gen_random_uuid()`
- `user_id`: `UUID REFERENCES users(id) ON DELETE CASCADE`
- `badge_id`: `VARCHAR(50) NOT NULL`
- `badge_name`: `VARCHAR(100) NOT NULL`
- `badge_tier`: `VARCHAR(20) NOT NULL`
- `unlocked_at`: `TIMESTAMPTZ DEFAULT NOW()`
- **Constraints & Indexes**: `uq_user_badge UNIQUE(user_id, badge_id)`.

### 7.7 `sync_logs`
- `id`: `UUID PRIMARY KEY DEFAULT gen_random_uuid()`
- `sync_date`: `DATE DEFAULT CURRENT_DATE NOT NULL`
- `status`: `VARCHAR(20) NOT NULL CHECK (status IN ('SUCCESS', 'FAILED'))`
- `trigger_type`: `VARCHAR(20) DEFAULT 'CRON' CHECK (trigger_type IN ('CRON', 'MANUAL'))`
- `categories_updated`: `INT DEFAULT 0`
- `duration_ms`: `INT DEFAULT 0`
- `details`: `TEXT`
- `created_at`: `TIMESTAMPTZ DEFAULT NOW()`
- **Indexes**: `idx_sync_logs_created` on `created_at DESC`.

---

## 8. HERMES AI DIRECT INGESTION & QUARANTINE PIPELINE

### 8.1 Workflow & Scheduled Cron
- **Cron Timing**: Every morning at `04:30 AM UTC` via native Hermes scheduler (`scripts/hermes_cron_setup.sh`).
- **Research Prompt**: Queries Stanford Sleep Medicine, Salk Institute Regulatory Biology, and Huberman Lab literature to compile 5 daily chronotype protocols.
- **Direct Database Ingestion**: Synthesized output is piped directly into `scripts/hermes_db_sync.sh` via STDIN or file argument.

### 8.2 JSON Schema Quarantine Guard (`jq`)
Before modifying PostgreSQL, `scripts/hermes_db_sync.sh` enforces strict quarantine:
1. **JSON Syntax**: Verifies valid JSON syntax via `jq empty`.
2. **Array Cardinality**: Asserts payload is a JSON array of exactly 5 elements (`length == 5`).
3. **Mandatory Schema Keys**: Verifies every element contains:
   - `chronotype`: Valid enum (`EARLY_LARK`, `STANDARD_DIURNAL`, `LATE_OWL`, `SHIFT_WORKER`, `BURNOUT_RECOVERY`).
   - `plan_date`: ISO 8601 string (`YYYY-MM-DD`).
   - `morning_protocol`: Object containing `wake_time`, `solar_lux_target`, `sunlight_exposure_min_minutes`, `instructions`.
   - `caffeine_window`: Object containing `earliest_sip_time`, `cutoff_time`, `first_cup_delay_minutes`, `max_daily_mg`.
   - `evening_winddown`: Object containing `curfew_start_time`, `screen_dimming_lux`, `recommended_practices`.
   - `substitutions`: Object containing `rainy_day`, `overcast_sky`, `indoor_worker`, `late_workout`, `shift_adaptation`.
4. **Quarantine Rejection Behavior**: If validation fails, `scripts/hermes_db_sync.sh` writes a record to `sync_logs` with `status='FAILED'`, leaves `daily_circadian_plans` completely untouched, and exits with code `1`.

### 8.3 Atomic Upsert Execution
When validated, updates execute within an atomic transaction:
```sql
INSERT INTO daily_circadian_plans (
    plan_date, chronotype, morning_protocol, caffeine_window,
    evening_winddown, substitutions, source_summary, updated_at
) VALUES (
    $1, $2, $3::jsonb, $4::jsonb, $5::jsonb, $6::jsonb, $7, NOW()
)
ON CONFLICT (plan_date, chronotype)
DO UPDATE SET
    morning_protocol = EXCLUDED.morning_protocol,
    caffeine_window = EXCLUDED.caffeine_window,
    evening_winddown = EXCLUDED.evening_winddown,
    substitutions = EXCLUDED.substitutions,
    source_summary = EXCLUDED.source_summary,
    updated_at = NOW();
```

---

## 9. APPLICATION SECURITY, RBAC & SYSTEM RESILIENCE

- **OWASP Top 10 Protections**:
  - **Strict Input Validation**: Bedtime/wake time 24h formats, sleep duration $1.0 - 18.0\text{h}$, sunlight $0 - 240\text{m}$, quality $1 - 10$, caffeine $0 - 1000\text{mg}$.
  - **Password Security**: Bcrypt with cost factor 12 and constant-time string comparisons (`subtle.ConstantTimeCompare`).
  - **Rate Limiting**: Sliding-window rate limiter on auth routes (`/api/v1/auth/login`, `/api/v1/auth/change-password`) allowing max 5 requests per minute per client IP. Excess requests receive `HTTP 429 Too Many Requests` with `Retry-After: 60`.
  - **Session Cookies**: Hardened cookies with `HttpOnly; SameSite=Lax; Path=/` (and `Secure` on TLS).
  - **CSRF Defense**: Validation of `HX-Request: true` header or anti-CSRF token on all mutating operations (`POST`, `PUT`, `DELETE`).
  - **Content Security Policy (CSP)**: Strict headers: `default-src 'self'; script-src 'self' 'unsafe-inline' https://unpkg.com https://cdn.tailwindcss.com; style-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net; img-src 'self' data:; connect-src 'self'; frame-ancestors 'none';`.
  - **Strict RBAC Guard**: Middleware rejects non-admin users attempting to access `/admin/*` or `/api/v1/admin/*` with `HTTP 403 Forbidden`.
  - **Anti-Blank Card Invariant**: Fallback query guarantees recommendation cards never render blank:
    ```sql
    SELECT * FROM daily_circadian_plans
    WHERE chronotype = $1 AND plan_date <= CURRENT_DATE
    ORDER BY plan_date DESC LIMIT 1;
    ```
  - **Database Connection Pool Tuning**: `pgxpool.Config` with `MaxConns=25`, `MinConns=5`, `MaxConnLifetime=1h`, `MaxConnIdleTime=30m`, `HealthCheckPeriod=1m`, and exponential backoff retry loop (up to 10 attempts).

---

## 10. 25-STEP AUTOMATED VERIFICATION SUITE CONTRACT (`verify.sh`)

Every step in `verify.sh` runs non-interactively and asserts concrete criteria:

1. **Step 1: Client Registration**: `POST /api/v1/auth/register` $\to$ Returns HTTP 201, sets session cookie.
2. **Step 2: Password Change**: `POST /api/v1/auth/change-password` $\to$ Returns HTTP 200; verify re-auth with new credentials.
3. **Step 3: Circadian Sleep Log**: `POST /api/v1/routine/log` $\to$ Validates calculation, returns HTTP 200, asserts $\text{CAI} \ge 80.0$.
4. **Step 4: Caffeine Intake Log**: `POST /api/v1/caffeine/log` (Double Espresso, 128mg) $\to$ Returns residual caffeine calculation.
5. **Step 5: 24h Circadian Phase Timeline**: `GET /api/v1/circadian/timeline` $\to$ Asserts all 11 phase windows returned in payload.
6. **Step 6: Sleep Debt & Social Jetlag**: `GET /api/v1/routine/sleep-debt` $\to$ Asserts rolling 7-day debt and social jetlag delta are returned.
7. **Step 7: Milestone Badges Engine**: `GET /api/v1/user/achievements` $\to$ Asserts `FIRST_DAWN` and `ADENOSINE_DEFENDER` unlocked.
8. **Step 8: CSV Routine Export**: `GET /api/v1/routine/export?format=csv` $\to$ Asserts `Content-Type: text/csv` and valid CSV headers/rows.
9. **Step 9: JSON Routine Export**: `GET /api/v1/routine/export?format=json` $\to$ Asserts `Content-Type: application/json` and valid JSON array.
10. **Step 10: JSON Schema Quarantine Guard Rejection**: Pipe malformed payload to `scripts/hermes_db_sync.sh` $\to$ Asserts exit code 1 and `status='FAILED'` in `sync_logs`.
11. **Step 11: Direct DB Sync Ingestion**: Execute `scripts/hermes_db_sync.sh scripts/sample_hermes_payload.json` $\to$ Asserts exit code 0 and `status='SUCCESS'` in `sync_logs`.
12. **Step 12: Daily Plan Recommendation**: `GET /api/v1/recommendations/today` $\to$ Asserts today's 5 chronotype protocols returned.
13. **Step 13: Environmental Weather Adaptation**: `GET /api/v1/recommendations/swap?weather=rainy` $\to$ Asserts indoor 10,000-lux lamp recommendation returned.
14. **Step 14: Client Hydration Increment**: `POST /api/v1/recommendations/hydration` $\to$ Asserts water counter increments to 1.
15. **Step 15: NSDR Session Completion**: `POST /api/v1/recommendations/nsdr-complete` $\to$ Asserts `nsdr_completed = true`.
16. **Step 16: Admin Authentication & RBAC Isolation**: Authenticate as `admin@routinecraft.test`; assert regular client gets `HTTP 403` on `/admin`.
17. **Step 17: Admin KPI & Analytics Retrieval**: `GET /api/v1/admin/kpis` $\to$ Asserts total users, active count, and average CAI returned.
18. **Step 18: Admin Protocols Override**: `POST /admin/plans/{id}/override` $\to$ Asserts `is_overridden = true` in `daily_circadian_plans`.
19. **Step 19: Admin User Directory Search & Status Toggle**: Search users, toggle status with `POST /admin/users/{id}/toggle-status`, assert `is_active` updated.
20. **Step 20: Admin User Inspection Dossier**: `GET /admin/users/{id}` $\to$ Asserts 14-day routine logs and caffeine history rendered.
21. **Step 21: Admin Sync Audit Log & Manual Trigger**: `POST /admin/sync/trigger` $\to$ Asserts new `SUCCESS` log entry created.
22. **Step 22: Admin Database Backup Generation**: `POST /admin/system/backup` $\to$ Asserts `.sql.gz` file generated in `backups/`.
23. **Step 23: Rate Limiting Brute-Force Guard**: Fire 6 consecutive login attempts within 10s $\to$ Asserts 6th request triggers `HTTP 429 Too Many Requests` with `Retry-After: 60`.
24. **Step 24: Security Headers & CSP Validation**: `GET /` $\to$ Asserts presence of `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, and Content Security Policy.
25. **Step 25: Container Health Probes & Graceful Teardown**: Query `GET /healthz` $\to$ Asserts HTTP 200; verify zero `TODO` comments or empty stubs across repository.

