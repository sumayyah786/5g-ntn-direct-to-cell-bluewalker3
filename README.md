# 5g-ntn-direct-to-cell-bluewalker3
Four-stage MATLAB simulation of 3GPP Release 17 5G NTN Direct-to-Cell link budget, Doppler shift, and Timing Advance compliance for BlueWalker 3 (NORAD 53807) over Hyderabad at 2 GHz S-band

Project Title

3GPP 5G NTN Direct-to-Cell Simulation: BlueWalker 3 Over Hyderabad

OVERVIEW

This project is a four-step MATLAB simulation that checks whether an ordinary smartphone in Hyderabad, India (17.395° N, 78.471° E) can connect directly to a Low Earth Orbit (LEO) satellite without a dish antenna. It models AST SpaceMobile’s BlueWalker 3 satellite (NORAD ID 53807) operating at 2 GHz (3GPP NTN S-band).

Normal 5G networks are built for stationary cell towers located a few kilometers away. When a regular phone (0 dBi antenna, 7 dB noise figure) tries to talk directly to a fast-moving LEO satellite hundreds of kilometers up, 

three problems break the link:

• Doppler frequency shift: The satellite's high speed stretches and compresses the 2 GHz radio frequency by up to ±45 kHz, shifting the signal outside its 15 kHz 5G channel.

• Propagation delay: Radio waves take 5.54 ms to 16.96 ms to go to space and back, which is much longer than the 0.67 ms limit allowed by normal terrestrial 5G timing.

• Signal loss: Across distances of 830 km to 2,542 km, signal power drops by 156.85 dB to 166.57 dB.
Instead of using fake fixed numbers, this project downloads public NORAD tracking data (TLE), predicts BlueWalker 3’s actual 24-hour path over Hyderabad, and tests how 3GPP Release 17 GPS-assisted pre-compensation fixes these problems.

OBJECTIVES

• Download public NORAD orbital data for BlueWalker 3 and find the exact times it flies over Hyderabad in a 24-hour window.

• Measure second-by-second distance, sky angle (elevation), Doppler frequency shift, and frequency drift rate (Hz/s) at 2 GHz.

• Calculate signal loss, round-trip delay, and signal quality (C/N₀) for a normal handheld smartphone (0 dBi antenna).

• Check if the link meets 3GPP Release 17 5G limits (15 kHz subcarrier spacing, 0.67 ms terrestrial Timing Advance, and a 10° minimum elevation angle).

TOOLS USED

• MATLAB (for math equations, gradient rate calculations, tables, CSV/MAT file saving, and plots)

• MATLAB Satellite Communications Toolbox (the only toolbox used: satelliteScenario, satellite, groundStation, access, accessIntervals, aer, and satelliteScenarioViewer)

• CelesTrak / NORAD Web Data (websave to download public TLE orbital files)

METHODOLOGY (Step by Step)

Methodology (Step by Step)

1. Step 1B (step1_orbital_passes.m) — Find Satellite Passes: Downloads the public TLE file for BlueWalker 3 (CATNR=53807), checks that the 3 lines are valid, sets up a 24-hour UTC simulation at 10-second steps, places a ground receiver in Hyderabad (17.395° N, 78.471° E), saves the visible pass times to bluewalker3_hyderabad_passes.csv, and opens the 3D globe viewer.
   
2. Step 2 (step2_doppler.m) — Measure Doppler Shift and Rate: Changes the step size to 1 second (86,401 points over 24 hours) at 2 GHz. Uses aer(gs, sat) to get compass angle, elevation angle, and straight-line distance (slantRange), calculates speed and Doppler shift using gradient(), saves bluewalker3_hyderabad_doppler.mat, and plots elevation, Doppler shift, and Doppler rate.
   
3. Step 3 (step3_link_budget.m) — Calculate Signal Quality and Delay: Loads Step 2 data and models a 34.0 dBW satellite beam sending signals to a standard smartphone (0.0 dBi antenna gain, 7.0 dB noise figure, 290 K noise temperature, 3.0 dB extra loss). Calculates one-way delay, Round-Trip Time (RTT), Free-Space Path Loss, and C/N₀. Saves bluewalker3_hyderabad_link_budget.csv and plots Pass 1 (step3_link_budget_pass1.png).
 
4. Step 4 (step4_ntn_compliance.m) — Check 3GPP 5G Limits: Compares raw Doppler and RTT against 15 kHz 5G subcarrier spacing, 1.5 kHz (10%) frequency tolerance, and the 0.67 ms terrestrial Timing Advance limit. Models GPS-assisted pre-compensation (±150 Hz residual error), filters usable time above 10° elevation, saves bluewalker3_5g_ntn_compliance.csv, and draws the 4-panel summary plot (step4_5g_ntn_compliance_pass1.png).
  
RESULTS

Across the 24-hour runs over Hyderabad, the simulation produced these verified numbers:
• Pass Visibility: BlueWalker 3 passed over Hyderabad 4 to 5 times (~39.5 to 40.2 minutes total above 0°), reaching peak angles of 30.65° (Run 1) and 53.05° (Run 2). Above the 10° urban elevation mask, usable service time was 18.9 minutes.

• Doppler Shift & Rate: Raw Doppler swung between ±44.96 kHz and ±45.43 kHz, with a maximum drop rate of -400.9 Hz/s (for the 30.65° pass) and -560.35 Hz/s (for the 53.05° pass).

• Subcarrier Shift & Fix: Normalized frequency offset hit 3.00 subcarriers (3.00x of 15 kHz), breaking the ±1.5 kHz limit. After GPS pre-compensation, residual frequency error stayed within ±150 Hz.

• Signal Quality & Delay: Across slant ranges of 830.3 km to 2,542.6 km, path loss was 156.85 dB to 166.57 dB, giving a healthy C/N₀ of 61.40 to 71.12 dB-Hz. One-way delay was 2.77 to 8.48 ms, making RTT 5.54 to 16.96 ms—which exceeds the 0.67 ms terrestrial 5G limit by 4.87 to 16.29 ms.

PLOTS Included in Project:

1. Step 1B 3D Globe View: Shows BlueWalker 3’s orbit path around Earth.
   
2. Step 2 24-Hour Plots: Three graphs showing elevation angles (0° to 53.05°), Doppler swings (±45.43 kHz), and drift rate spikes (-560.35 Hz/s).
   
3. step3_link_budget_pass1.png: Three-panel graph for Pass 1 showing elevation against the 10° red line, U-shaped 1-way delay, and C/N₀ peaking in the middle of the pass.
   
4. step4_5g_ntn_compliance_pass1.png: Four-panel graph for Pass 1 proving raw Doppler crosses ±15 kHz lines, normalized offset reaches ~2.3–3.0x subcarrier spacing, residual error stays flat inside ±1.5 kHz bounds, and RTT stays well above the 0.67 ms terrestrial limit.

HOW TO RUN codes

Clone or download this repository.
Open the MATLAB files in MATLAB.
Run the main simulation file.
Review the generated outputs and plots.

LIMITATIONS

• Math Formulas Only (No Data Bits): The code uses math equations to check signal strength and frequency shift, instead of sending real 5G data bits and counting data errors (Bit Error Rate).

• Simple Signal Loss Model: The code uses Free-Space Path Loss plus a flat 3 dB extra loss, rather than simulating Hyderabad buildings, trees, signal reflections, or rain.

• Simplified Frequency Fix: The code uses a smooth math curve (tanh) to show residual Doppler error (±150 Hz), rather than building a live receiver tracking loop.

• One Satellite & Assumed Specs: The simulation tracks only one satellite (giving 18.9 usable minutes per day instead of 24/7 coverage) and uses standard assumed numbers for satellite transmit power (34 dBW) and phone antenna gain (0 dBi).

FUTURE IMPROVEMENTS

• Step 5 — Python 5G Data Error Simulation: Connect the Step 4 CSV file to a Python (NumPy, Pandas, Matplotlib) script to send real 5G QPSK-OFDM data bits through the BlueWalker 3 Doppler curve and plot Bit Error Rate (BER) before and after GPS frequency correction.

• Real City Fading & Shadowing: Replace the flat 3 dB extra loss with 3GPP city signal fading and building blockage models for Hyderabad.

• Live Receiver Tracking Loop: Replace the tanh formula with a real pilot-based frequency tracking loop inside the phone receiver.

• Multi-Satellite Coverage: Add multiple LEO satellites to test 24/7 continuous coverage and satellite-to-satellite handovers over Hyderabad



