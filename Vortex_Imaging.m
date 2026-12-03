%% Three-target measurements: range spectrum and MUSIC/R-MUSIC projections
clear variables;clc;close all;
project_dir=fileparts(mfilename('fullpath'));
addpath(fullfile(project_dir,'functions'),'-begin');
output_dir=fullfile(project_dir,'results');
if ~exist(output_dir,'dir'),mkdir(output_dir);end

%% Parameters and raw measurement loading
c=299792458;T=100e-6;B=3e9;K=B/T;
fc=15e9;f0=16.5e9; % Chirp starting frequency; spatial-response reference frequency
modes=-7:7;Meas_time=2;interp_times=4;
fre_start=4731;fre_stop=4890;
sig_echo=cell(length(modes),1);
for count=1:length(modes)
    filename=sprintf('radar-3targ-0103-15-18g-100msam-400us-L%d-%d.mat',modes(count),Meas_time);
    sig_echo{count}=Echo(fullfile(project_dir,'data',filename),'Channel_2');
    sig_echo{count}.mode=modes(count);
end
samplerate=sig_echo{1}.SignalData.physical.samplerate;
period_point=round(T*samplerate);Nfft=interp_times*period_point;
f_axis=linspace(0,samplerate,Nfft); % Preserve the original range-axis convention
range_axis=f_axis(fre_start:fre_stop)*c/(2*K)-56;
raw_spectrum=complex(zeros(length(modes),Nfft));
for count=1:length(modes)
    assert(sig_echo{count}.SignalData.physical.samplerate==samplerate,'Inconsistent sampling rates');
    raw=sig_echo{count}.SignalData.samples{1};
    raw_spectrum(count,:)=fft(raw(1:period_point),Nfft).';
end

%% Dechirped range cut (the receiver has already dechirped the oscilloscope input)
zero_mode=find(modes==0);
cut=abs(raw_spectrum(zero_mode,fre_start:fre_stop));
cut_db=20*log10(max(cut/max(cut),realmin));
% Plot the normalized zero-mode range cut before filtering and windowing.
figure('Name','Dechirped range spectrum','Color','w');
plot(range_axis,cut_db,'LineWidth',1.3);grid on;axis square;
xlabel('Range / m');ylabel('Normalized amplitude / dB');ylim([-50 0]);
savefig(gcf,fullfile(output_dir,'Dechirped_Range_Spectrum.fig'));
exportgraphics(gcf,fullfile(output_dir,'Dechirped_Range_Spectrum.png'),'Resolution',180);

%% Generate MUSIC and original-field-of-view R-MUSIC projections in sequence
music_result=MUSIC(raw_spectrum,range_axis,modes,output_dir,fre_start,fre_stop);
rmusic_result=RMUSIC(raw_spectrum,range_axis,modes,output_dir,fre_start,fre_stop);
save(fullfile(output_dir,'Reconstruction.mat'),'music_result','rmusic_result', ...
    'cut','cut_db','range_axis','modes','Meas_time','fc','f0','T','B','samplerate','Nfft');
fprintf('Completed: range cut and MUSIC/R-MUSIC projections saved.\n');
