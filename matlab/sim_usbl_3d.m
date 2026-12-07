%% Passive listening: USBL 18/34, 4 + 1 elevated hydrophone array
clear; clc; close all;

c   = 1500;  fs = 192e3;  T = 0.5;
band = [18e3 34e3];
SNR = 10;                       % dB per channel

% --- Geometry (ASSUMED: square side 5 cm + central element 3 cm above) ---
a   = 0.05;  h = 0.03;
pos = [ a/2  a/2 0;
       -a/2  a/2 0;
       -a/2 -a/2 0;
        a/2 -a/2 0;
        0     0  h];            % [x y z] in metres
M   = size(pos,1);

% --- True source direction (azimuth, elevation) ---
az0 = 50; el0 = 30;
u0  = [cosd(el0)*cosd(az0), cosd(el0)*sind(az0), sind(el0)];

% --- Source: band-limited noise ---
N   = round(T*fs); N = N + mod(N,2);
f   = [0:N/2-1, -N/2:-1].' * fs/N;
w   = randn(N,1);
W   = fft(w) .* (abs(f)>=band(1) & abs(f)<=band(2));
s   = real(ifft(W)); s = s/std(s);

% --- Plane-wave propagation ---
tau = -(pos*u0.')/c;
S   = fft(s);
x   = zeros(N,M);
for m = 1:M
    x(:,m) = real(ifft(S .* exp(-1j*2*pi*f*tau(m))));
end
x = x + sqrt(mean(x(:).^2)/10^(SNR/10)) * randn(size(x));

% --- Broadband delay-and-sum beamformer over (az, el) ---
L   = 2048; nfr = floor(N/L);
fb  = (0:L-1).'*fs/L; fb(fb>fs/2) = fb(fb>fs/2)-fs;
idx = find(abs(fb)>=band(1) & abs(fb)<=band(2) & fb>0);
win = 0.5-0.5*cos(2*pi*(0:L-1).'/L);

AZ = -180:2:180;  EL = 0:2:90;
P  = zeros(numel(EL), numel(AZ));

Xf = zeros(numel(idx), M, nfr);
for k = 1:nfr
    X = fft(x((k-1)*L+(1:L),:).*win);
    Xf(:,:,k) = X(idx,:);
end

for ie = 1:numel(EL)
    for ia = 1:numel(AZ)
        u  = [cosd(EL(ie))*cosd(AZ(ia)), cosd(EL(ie))*sind(AZ(ia)), sind(EL(ie))];
        ts = -(pos*u.')/c;
        A  = exp(1j*2*pi*fb(idx)*ts.');
        acc = 0;
        for k = 1:nfr
            acc = acc + sum(abs(sum(Xf(:,:,k).*A,2)).^2);
        end
        P(ie,ia) = acc;
    end
end
P = P/max(P(:));
[~,im] = max(P(:)); [ie,ia] = ind2sub(size(P),im);
fprintf('True: az=%g, el=%g | Estimated: az=%g, el=%g\n', az0, el0, AZ(ia), EL(ie));

figure; imagesc(AZ,EL,10*log10(P)); axis xy; colorbar; caxis([-15 0]);  % clim em R2022a+
xlabel('Azimuth [deg]'); ylabel('Elevation [deg]');
title('Beamformer power (dB), band 18-34 kHz'); hold on;
plot(az0,el0,'wo','MarkerSize',10,'LineWidth',2);
