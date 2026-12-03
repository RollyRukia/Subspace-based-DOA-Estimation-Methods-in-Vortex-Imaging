# Measured-data reconstruction package

Run `Vortex_Imaging.m` in MATLAB. Keep the `data` and `functions` directories beside it.
The package uses MATLAB R2023b and Signal Processing Toolbox (`blackman`, `findpeaks`).

`Echo.m` reads the original oscilloscope records. `MUSIC.p` and `RMUSIC.p` are generated
from the corresponding functions using the native MATLAB `pcode` command with
the `-R2022a` format option (requires MATLAB R2022a or later). Their M source
files are not included in this submission package. P-code does not change the algorithm.

The 15 records contain measurement 2, modes -7:7, sampled at 100 MHz. The first 100 us
is processed. The receiver has already dechirped the measured signal. The main program
plots the normalized zero-mode range spectrum before filtering/windowing, and then calls
the two algorithm functions in sequence. 