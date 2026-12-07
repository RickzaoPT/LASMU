%% Simulacao: array linear de hidrofones, escuta passiva
clear; clc; close all;

c   = 1500;        % velocidade do som [m/s]
fs  = 96e3;        % frequencia de amostragem [Hz]
T   = 2;           % duracao [s]
N   = 4;           % n de hidrofones
d   = 0.05;        % espacamento [m]
SNR = 10;          % SNR por canal [dB]
th0 = 40;          % DOA verdadeiro (graus, rel. a normal do array)
band = [500 8000]; % banda de analise [Hz]

t   = (0:1/fs:T-1/fs).';  nfft = numel(t);
f   = [0:nfft/2-1, -nfft/2:-1].' * fs/nfft;
xm  = ((0:N-1) - (N-1)/2) * d;

%% Fonte: ruido de maquina = banda larga modulada + harmonicas
w   = randn(nfft,1);
mask = abs(f) > 300 & abs(f) < 6000;
bb  = real(ifft(fft(w).*mask));  bb = bb/std(bb);
f0  = 80;
harm = sum(cos(2*pi*(1:10).*f0.*t) ./ (1:10), 2);
s   = (1 + 0.5*sin(2*pi*7*t)).*bb + 0.5*harm;

%% Propagacao (atraso fracionario no dominio da frequencia)
tau = xm * sind(th0) / c;
S   = fft(s);
x   = zeros(nfft,N);
for m = 1:N
    x(:,m) = real(ifft(S .* exp(-1j*2*pi*f*tau(m))));
end

%% Ruido ambiente (branco; trocar por espectro de Wenz)
Ps = mean(x(:).^2);
x  = x + sqrt(Ps/10^(SNR/10)) * randn(size(x));

%% Beamforming convencional (delay-and-sum) em frequencia
L   = 4096; nfr = floor(nfft/L);
fb  = (0:L-1).'*fs/L;  fb(fb>fs/2) = fb(fb>fs/2)-fs;
idx = find(abs(fb)>=band(1) & abs(fb)<=band(2));
win = 0.5-0.5*cos(2*pi*(0:L-1).'/L);   % Hann sem toolbox
th  = -90:0.5:90;
P   = zeros(size(th));
for k = 1:nfr
    X = fft(x((k-1)*L+(1:L),:).*win);
    for i = 1:numel(th)
        a = exp(1j*2*pi*fb(idx)*(xm*sind(th(i))/c));
        y = sum(X(idx,:).*a, 2);
        P(i) = P(i) + sum(abs(y).^2);
    end
end
P = P/max(P);
[~,i0] = max(P);
fprintf('DOA real = %.1f, estimado = %.1f\n', th0, th(i0));

figure; plot(th, 10*log10(P)); grid on; ylim([-20 0]);
xlabel('Angulo [graus]'); ylabel('Potencia [dB]'); title('Beampattern / espectro espacial');
