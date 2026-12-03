clear all;clc;close all;

%setup
if ~exist('figs','dir')
    mkdir('figs');
end

%part1_1
consoleStart;
I = imread('image.png');

fprintf("The size : (%d,%d,%d)\nThe class : %s\n", size(I), class(I));
consoleEnd('fig_1_1');

if size(I, 3) == 3
    I = rgb2gray(I);
end

figure;
imshow(I);
title('Grayscale image');
savepng('fig_1_1_1');

%part1_2
consoleStart;
[audio, Fs] = audioread('audio.wav');
%sound(audio, Fs);
audioDuration = length(audio) / Fs;
fprintf("\nThe Frequncy : %d\nThe AudioDuration : %d\n",Fs,audioDuration);
consoleEnd('fig_1_2');

%part1_3
text = fileread('text.txt');
text = lower(text);
text = regexprep(text, '\s+', ' ');
text = strtrim(text);


%part2_1
consoleStart;
I_small = imresize(I, [128 192]);
fprintf("\nThe new size : (%d,%d)\n", size(I_small));

[H, W] = size(I_small);
imageSamples = double(I_small(:));

fprintf("\nThe size(imagesample) : (%d,%d)\n",size(imageSamples));
fprintf("The numel(imagesample) : %d\n",numel(imageSamples));

image = reshape(uint8(imageSamples),[H,W]);
fprintf("Is equal reshape vs I_small : %d\n", isequal(image, I_small));
consoleEnd('fig_2_1');

figure;
imshow(I_small);
title('Resized grayscale image (128x192)');
savepng('fig_2_1_1');


%part2_2
consoleStart;
valid = (text >= 'a' & text <= 'z') | (text == ' ');
assert(all(valid),'Only English letters and spaces are allowed.');
codes = double(text)- double('a') + 1;
codes(text == ' ') = 27;
textSamples = codes(:);

fprintf("\nThe size of test : (%d,%d)",size(text));
fprintf("\nThe size of textsample : (%d,%d)\n",size(textSamples));
fprintf("Is equal numel(text) vs numel(textsample) : %d\n", numel(text) == numel(textSamples));
consoleEnd('fig_2_2');

%part3
consoleStart;
textCodes = textSamples(:); % one code per character
L_text = 160; % samples per character
textSamples = repelem(textCodes, L_text); % hold every code

textSamples = textSamples(:);
imageSamples = imageSamples(:);
audio = audio(:);
N_text = numel(textSamples);
N_image = numel(imageSamples);
N_audio = numel(audio);

T_audio = N_audio/Fs;
T_image = N_image/Fs;
T_text = N_text/Fs;

fprintf("N_text  = %d  ,  T_text  = %.4f s\n", N_text, T_text);
fprintf("N_image = %d  ,  T_image = %.4f s\n", N_image, T_image);
fprintf("N_audio = %d  ,  T_audio = %.4f s\n", N_audio, T_audio);
fprintf("Fs * audioDuration = %d\n", round(Fs*audioDuration));
fprintf("Is equal N_audio vs Fs*audioDuration : %d\n", N_audio == round(Fs*audioDuration));
consoleEnd('fig_3_1');

%part4_1
N = max([N_text, N_image, N_audio]);
m_text = [textSamples; zeros(N- N_text, 1)];
m_image = [imageSamples; zeros(N- N_image, 1)];
m_audio = [audio; zeros(N- N_audio, 1)];

%part4_2
t = (0:N-1).' / Fs;

figure;
subplot(3,1,1);
plot(t, m_text);
xlabel('Time (s)');
ylabel('Character code');
title('Text message');
grid on;
subplot(3,1,2);
plot(t, m_image);
xlabel('Time (s)');
ylabel('Pixel value');
title('Image message');
grid on;
subplot(3,1,3);
plot(t, m_audio);
xlabel('Time (s)');
ylabel('Amplitude');
title('Audio message');
grid on;
savepng('fig_4_2_1');


figure;
stem(t(1:N_text), m_text(1:N_text), '.');
xlabel('Time (s)');
ylabel('Character code');
title('Text message- original samples');
grid on;
savepng('fig_4_2_2',[1000 450]);

%part4_3

f = (-floor(N/2):ceil(N/2)-1).' * (Fs/N);
X_text = fftshift(fft(m_text));
X_image = fftshift(fft(m_image));
X_audio = fftshift(fft(m_audio));

figure;
subplot(3,1,1);
plot(f, abs(X_text));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Text spectrum');
grid on;
subplot(3,1,2);
plot(f, abs(X_image));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Image spectrum');
grid on;
subplot(3,1,3);
plot(f, abs(X_audio));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Audio spectrum');
grid on;
savepng('fig_4_3_1');

%part4_4
consoleStart;
fprintf("Text  : original = %d , zeros = %d , final = %d\n", N_text, N-N_text, N);
fprintf("Image : original = %d , zeros = %d , final = %d\n", N_image, N-N_image, N);
fprintf("Audio : original = %d , zeros = %d , final = %d\n", N_audio, N-N_audio, N);
fprintf("\nIs equal text vs textsample : %d", isequal(m_text(1:N_text), textSamples));
fprintf("\nIs equal audio vs audiosample : %d", isequal(m_audio(1:N_audio), audio));
fprintf("\nIs equal image vs imagesample : %d\n", isequal(m_image(1:N_image), imageSamples));
idx0 = floor(N/2)+1;
fprintf("\nFrequency resolution before padding (text)  : %.4f Hz\n", Fs/N_text);
fprintf("Frequency resolution after padding          : %.4f Hz\n", Fs/N);
fprintf("\nf(idx0) = %g Hz\n", f(idx0));
fprintf("Text  : |X(0)| = %.2f , sum = %.2f\n", abs(X_text(idx0)), sum(m_text));
fprintf("Image : |X(0)| = %.2f , sum = %.2f\n", abs(X_image(idx0)), sum(m_image));
fprintf("Audio : |X(0)| = %.2f , sum = %.2f\n", abs(X_audio(idx0)), sum(m_audio));
consoleEnd('fig_4_4');

%part5_0 : Normalization

% Text normalization to [-1, 1]
m_text_n = zeros(size(m_text));
m_text_n(1:N_text) = 2*(m_text(1:N_text)-1)/26 - 1;

% Image normalization to [-1, 1]
m_image_n = zeros(size(m_image));
m_image_n(1:N_image) = 2*double(m_image(1:N_image))/255 - 1;

% Audio normalization to [-1, 1]
m_audio_n = zeros(size(m_audio));
m_audio_n(1:N_audio) = m_audio(1:N_audio) / max(abs(m_audio(1:N_audio)));

%part5_1
Ac = 1;
mu = 0.8;
fc_AM = 2000;
carrier_AM = Ac*cos(2*pi*fc_AM*t);
s_AM = Ac*(1 + mu*m_text_n).*cos(2*pi*fc_AM*t);

%5_1_4
n_show_text = 2000;
figure;
subplot(3,1,1);
plot(t(1:n_show_text), m_text_n(1:n_show_text));
xlabel('time (t)');
ylabel('Amp');
title('Text');
grid on;
subplot(3,1,2);
plot(t(1:n_show_text), carrier_AM(1:n_show_text));
xlabel('time (t)');
ylabel('Amp');
title('Carrier');
grid on;
subplot(3,1,3);
plot(t(1:n_show_text), s_AM(1:n_show_text));
xlabel('time (t)');
ylabel('Amp');
title('Signal');
grid on;
savepng('fig_5_1_4');
%5_1_5
X_s_AM = fftshift(fft(s_AM));
figure;
plot(f, abs(X_s_AM));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Signal spectrum');
grid on;
savepng('fig_5_1_5',[1000 450]);

%part5_2:
Ac = 1;
fc_SSB = 3000;
m_hilbert = imag(hilbert(m_image_n));
carrier_cos = cos(2*pi*fc_SSB*t);
carrier_sin = sin(2*pi*fc_SSB*t);
% Upper Sideband (USB)
s_SSB = Ac*(m_image_n.*carrier_cos - m_hilbert.*carrier_sin);
X_s_SSB = fftshift(fft(s_SSB));
n_show_image = 2000;
figure;
subplot(3,1,1);
plot(t(1:n_show_image), m_image_n(1:n_show_image));
xlabel('time (t)');
ylabel('Amp');
title('Image');
grid on;
subplot(3,1,2);
plot(t(1:n_show_image), s_SSB(1:n_show_image));
xlabel('time (t)');
ylabel('Amp');
title('Signal');
grid on;
subplot(3,1,3);
plot(f, abs(X_s_SSB));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Signal spectrum');
grid on;
savepng('fig_5_2_5');

%part5_3
Ac = 1;
fc_FM = 6000;
delta_f = 1000;
kf = delta_f;

% Discrete-time integration
message_integral = cumsum(m_audio_n)/Fs;
% Generate FM signal
s_FM = Ac*cos(2*pi*fc_FM*t + 2*pi*kf*message_integral);
X_s_FM = fftshift(fft(s_FM));
n_show_audio = 2000;
figure;
subplot(3,1,1);
plot(t(1:n_show_audio), m_audio_n(1:n_show_audio));
xlabel('time (t)');
ylabel('Amp');
title('Audio');
grid on;
subplot(3,1,2);
plot(t(1:n_show_audio), s_FM(1:n_show_audio));
xlabel('time (t)');
ylabel('Amp');
title('Signal');
grid on;
subplot(3,1,3);
plot(f, abs(X_s_FM));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Signal spectrum');
grid on;
savepng('fig_5_3_5');


%part5_4
%1
figure;
subplot(3,1,1);
plot(t(1:n_show_text), s_AM(1:n_show_text));
xlabel('time (t)');
ylabel('Amp');
title('Signal AM');
grid on;
subplot(3,1,2);
plot(t(1:n_show_image), s_SSB(1:n_show_image));
xlabel('time (t)');
ylabel('Amp');
title('Signal SSB');
grid on;
subplot(3,1,3);
plot(t(1:n_show_audio), s_FM(1:n_show_audio));
xlabel('time (t)');
ylabel('Amp');
title('Signal FM');
grid on;
savepng('fig_5_4_1');

%2
figure;
subplot(3,1,1);
plot(f, abs(X_s_AM));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Signal AM spectrum');
grid on;
subplot(3,1,2);
plot(f, abs(X_s_SSB));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Signal SSB spectrum');
grid on;
subplot(3,1,3);
plot(f, abs(X_s_FM));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Signal FM spectrum');
grid on;
savepng('fig_5_4_2');

%3
pos = f >= 0;
X_image_n = fftshift(fft(m_image_n));
figure;
subplot(2,1,1);
plot(f(pos), abs(X_image_n(pos)));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Image message spectrum');
grid on;
subplot(2,1,2);
plot(f(pos), abs(X_s_SSB(pos)));
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('SSB (USB) signal spectrum');
grid on;
savepng('fig_5_4_3',[1000 600]);

%4
df_list = [250 1000 1800];
figure;
for i = 1:numel(df_list)
    s_tmp = Ac*cos(2*pi*fc_FM*t + 2*pi*df_list(i)*message_integral);
    X_tmp = fftshift(fft(s_tmp));
    subplot(numel(df_list),1,i);
    plot(f(pos), abs(X_tmp(pos)));
    xlabel('Frequency (Hz)');
    ylabel('|DFT|');
    title(sprintf('FM spectrum, Delta f = %d Hz', df_list(i)));
    grid on;
end
savepng('fig_5_4_4');

%5
figure;
subplot(2,1,1);
plot(f, abs(X_text));
xlim([-400 400]);
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Text spectrum (zoom)');
grid on;
subplot(2,1,2);
plot(f, abs(X_s_AM));
xlim([fc_AM-400 fc_AM+400]);
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('AM spectrum (zoom around carrier)');
grid on;
savepng('fig_5_4_5',[1000 600]);

%part6_1
consoleStart;
envelope_AM = abs(hilbert(s_AM));
m_text_rec = (envelope_AM/Ac - 1)/mu;
idx = (0:numel(textCodes)-1).' * L_text + L_text/2;
text_codes_rec = round((m_text_rec(idx)+1)*13 + 1);
text_codes_rec = min(max(text_codes_rec,1),27);
text_rec = char(text_codes_rec.' + double('a') - 1);
text_rec(text_codes_rec.' == 27) = ' ';
match_percent = 100*mean(text_rec == text);
wrong_chars = sum(text_rec ~= text);
fprintf("Is equal text_rec vs text : %d\n", isequal(text_rec, text));
fprintf("Match percent : %.2f %%\n", match_percent);
fprintf("Wrong characters : %d of %d\n", wrong_chars, numel(text));
fprintf("Original  : %s\n", text);
fprintf("Recovered : %s\n", text_rec);
consoleEnd('fig_6_1');

figure;
subplot(2,1,1);
plot(t(1:n_show_text), s_AM(1:n_show_text), 'DisplayName', 'AM signal');
hold on;
plot(t(1:n_show_text), envelope_AM(1:n_show_text), 'r', 'LineWidth', 1.5, 'DisplayName', 'Envelope');
xlabel('time (t)');
ylabel('Amp');
title('AM signal and its envelope');
legend('Location','northeast');
grid on;
subplot(2,1,2);
plot(t(1:n_show_text), m_text_n(1:n_show_text), 'DisplayName', 'Original message');
hold on;
plot(t(1:n_show_text), m_text_rec(1:n_show_text), 'r', 'DisplayName', 'Recovered message');
xlabel('time (t)');
ylabel('Amp');
title('Original and recovered text message');
legend('Location','northeast');
grid on;
savepng('fig_6_1_1',[1000 650]);

figure;
plot(1:numel(textCodes), textCodes, 'bo', 'MarkerSize', 7, 'DisplayName', 'Original codes');
hold on;
plot(1:numel(textCodes), text_codes_rec, 'rx', 'MarkerSize', 7, 'DisplayName', 'Recovered codes');
xlabel('Character index');
ylabel('Character code');
title('Original and recovered character codes');
legend('Location','northeast');
grid on;
savepng('fig_6_1_2',[1000 450]);

%part6_2
Wm = 4000;
mixed_SSB = 2*s_SSB.*cos(2*pi*fc_SSB*t);
[b,a] = butter(5, Wm/(Fs/2), 'low');
m_image_rec = filtfilt(b,a,mixed_SSB);
image_rec = reshape(m_image_rec(1:N_image), H, W);
image_rec = uint8(min(max(round((image_rec+1)*255/2),0),255));

figure;
imshow(image_rec);
title('Reconstructed Image');
savepng('fig_6_2_1');

figure;
imagesc(abs(double(I_small) - double(image_rec)));
colormap(gray);
colorbar;
axis image;
xlabel('Column');
ylabel('Row');
title('Absolute error image');
savepng('fig_6_2_2');

X_mixed = fftshift(fft(mixed_SSB));
X_rec_img = fftshift(fft(m_image_rec));
figure;
plot(f(pos), abs(X_mixed(pos)), 'DisplayName', 'Before low-pass filter');
hold on;
plot(f(pos), abs(X_rec_img(pos)), 'r', 'DisplayName', 'After low-pass filter');
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Spectrum of the mixer output before and after filtering');
legend('Location','northeast');
grid on;
savepng('fig_6_2_3',[1000 450]);

%part6_3
z_FM = hilbert(s_FM);
phase_FM = unwrap(angle(z_FM));
instantaneous_frequency = gradient(phase_FM)*Fs/(2*pi);
m_audio_rec = (instantaneous_frequency-fc_FM)/kf;
audio_rec = m_audio_rec(1:N_audio) * max(abs(audio));
audiowrite('audio_rec.wav', max(min(audio_rec,1),-1), Fs);

figure;
subplot(2,1,1);
plot((0:N_audio-1)/Fs, audio, 'DisplayName', 'Original audio');
xlabel('Time (s)');
ylabel('Amplitude');
title('Original audio');
legend('Location','northeast');
grid on;
subplot(2,1,2);
plot((0:N_audio-1)/Fs, audio_rec, 'r', 'DisplayName', 'Reconstructed audio');
xlabel('Time (s)');
ylabel('Amplitude');
title('Reconstructed Audio');
legend('Location','northeast');
grid on;
savepng('fig_6_3_1',[1000 650]);

seg = 5*Fs + (1:800);
figure;
plot(seg/Fs, audio(seg), 'DisplayName', 'Original audio');
hold on;
plot(seg/Fs, audio_rec(seg), 'r', 'DisplayName', 'Reconstructed audio');
xlabel('Time (s)');
ylabel('Amplitude');
title('Original and reconstructed audio (zoom)');
legend('Location','northeast');
grid on;
savepng('fig_6_3_2',[1000 450]);

X_a = fftshift(fft(m_audio));
X_a_rec = fftshift(fft([audio_rec; zeros(N-N_audio,1)]));
figure;
plot(f(pos), abs(X_a(pos)), 'DisplayName', 'Original audio');
hold on;
plot(f(pos), abs(X_a_rec(pos)), 'r', 'DisplayName', 'Reconstructed audio');
xlabel('Frequency (Hz)');
ylabel('|DFT|');
title('Spectrum of original and reconstructed audio');
legend('Location','northeast');
grid on;
savepng('fig_6_3_3',[1000 450]);

%part6_4
consoleStart;
mse_text = mean((m_text_n(1:N_text) - m_text_rec(1:N_text)).^2);
mse_image = mean((m_image_n(1:N_image) - m_image_rec(1:N_image)).^2);
mse_audio = mean((m_audio_n(1:N_audio) - m_audio_rec(1:N_audio)).^2);
psnr_image = psnr(image_rec, I_small);
snr_audio = 10*log10(sum(audio.^2)/sum((audio-audio_rec).^2));
fprintf("Text  : match = %.2f %% , MSE = %.4e\n", match_percent, mse_text);
fprintf("Image : MSE = %.4e , PSNR = %.2f dB\n", mse_image, psnr_image);
fprintf("Audio : MSE = %.4e , SNR = %.2f dB\n", mse_audio, snr_audio);
consoleEnd('fig_6_4');

figure;
subplot(1,3,1);
imshow(I_small);
title('Original image');
subplot(1,3,2);
imshow(image_rec);
title('Reconstructed image');
subplot(1,3,3);
imagesc(abs(double(I_small) - double(image_rec)));
colormap(gray);
axis image off;
title('Absolute error');
savepng('fig_6_4_1',[1200 420]);

figure;
bar(categorical({'Text (AM)','Image (SSB)','Audio (FM)'}), [mse_text mse_image mse_audio], 'DisplayName', 'MSE');
set(gca,'YScale','log');
xlabel('Message');
ylabel('MSE (normalized to [-1,1])');
title('MSE of the recovered messages');
legend('Location','northwest');
grid on;
savepng('fig_6_4_2',[800 450]);

fid = fopen('results.tex','w');
fprintf(fid,'\\renewcommand{\\matchPercent}{%.2f}\n', match_percent);
fprintf(fid,'\\renewcommand{\\wrongChars}{%d}\n', wrong_chars);
fprintf(fid,'\\renewcommand{\\mseText}{%s}\n', sci(mse_text));
fprintf(fid,'\\renewcommand{\\mseImage}{%s}\n', sci(mse_image));
fprintf(fid,'\\renewcommand{\\mseAudio}{%s}\n', sci(mse_audio));
fprintf(fid,'\\renewcommand{\\psnrImage}{%.2f}\n', psnr_image);
fprintf(fid,'\\renewcommand{\\snrAudio}{%.2f}\n', snr_audio);
fclose(fid);

function consoleStart
    if isfile('console_tmp.txt')
        delete('console_tmp.txt');
    end
    diary('console_tmp.txt');
    diary on;
end

function consoleEnd(name)
    diary off;
    str = strtrim(fileread('console_tmp.txt'));
    p = fullfile('figs', [name '.png']);
    if isfile(p)
        return;
    end
    lens = cellfun(@numel, strsplit(str, newline));
    nLines = sum(max(1, ceil(lens/100)));
    f = figure('Color','w','Visible','off','Units','pixels','Position',[100 100 900 30+22*nLines]);
    annotation(f,'textbox',[0.01 0 0.98 1],'String',str,'FontName','Consolas','FontSize',12,'EdgeColor','none','Interpreter','none','VerticalAlignment','top');
    exportgraphics(f,p,'Resolution',200);
    close(f);
end

function savepng(name,sz)
    f = gcf;
    if nargin >= 2
        f.Position(3:4) = sz;
    elseif isempty(findall(f,'Type','image'))
        f.Position(3:4) = [1000 800];
    end
    ax = findall(f,'Type','axes');
    for k = 1:numel(ax)
        a = ax(k);
        h = a.Children;
        h = h(arrayfun(@(x) ~isa(x,'matlab.graphics.primitive.Image'), h));
        if isempty(a.Legend) && ~isempty(h) && ~isempty(a.Title.String)
            legend(a, h(1), a.Title.String, 'Location', 'northeast', 'Interpreter', 'none');
        end
    end
    exportgraphics(f, fullfile('figs',[name '.png']), 'Resolution', 200);
end

function s = sci(x)
    if x == 0
        s = '0';
        return;
    end
    e = floor(log10(abs(x)));
    s = sprintf('%.2f \\times 10^{%d}', x/10^e, e);
end
