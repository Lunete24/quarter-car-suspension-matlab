%% CEYREK ARAC (QUARTER-CAR) SUSPANSIYON MODELI - etkilesimli surum

%  Hareket denklemleri:
%   ms*xs'' = -ks*(xs - xu) - cs*(xs' - xu')
%   mu*xu'' =  ks*(xs - xu) + cs*(xs' - xu') - kt*(xu - zr) - ct*(xu' - zr')
%
%  Durum vektoru: x = [xs; xs'; xu; xu'],  giris: u = [zr; zr']
%  Sadece temel MATLAB kullanir (toolbox gerekmez). R2018b veya ustu onerilir.

clear; clc; close all;

%% 1) KULLANICIDAN PARAMETRELER (Enter = varsayilan)
fprintf('=== CEYREK ARAC MODELI ===\n');
fprintf('Degerleri girin, varsayilani kullanmak icin sadece Enter''a basin.\n\n');

p.ms = oku('Govde kutlesi ms [kg]',               300,    false);
p.mu = oku('Tekerlek kutlesi mu [kg]',             40,     false);
p.ks = oku('Suspansiyon yay sabiti ks [N/m]',      20000,  false);
p.cs = oku('Suspansiyon sonumleme cs [N.s/m]',     1500,   true);
p.kt = oku('Lastik yay sabiti kt [N/m]',           200000, false);
p.ct = oku('Lastik sonumleme ct [N.s/m]',          50,     true);

fprintf('\nYol profili secin:\n  1) Tumsek\n  2) Cukur\n  3) Sinus (dalgali yol)\n');
yol.tip = round(oku('Secim', 1, false));
if ~ismember(yol.tip, [1 2 3]), yol.tip = 1; end
yol.V  = oku('Arac hizi [km/h]', 36, false) / 3.6;   % m/s
if yol.tip == 3
    yol.h = oku('Dalga genligi [cm]', 2, false) / 100;
    yol.L = oku('Dalga boyu [m]', 5, false);
else
    yol.h = oku('Tumsek/cukur yuksekligi [cm]', 5, false) / 100;
    yol.L = oku('Tumsek/cukur uzunlugu [m]', 1, false);
end
yol.t0 = 0.5;                       % yol girdisinin basladigi an [s]
Tb = yol.L / yol.V;                 % engelin uzerinde gecen sure [s]
if yol.tip == 3, Tson = 6; else, Tson = yol.t0 + Tb + 3; end

%% 2) MODEL VE MODAL ANALIZ
[A, B] = model(p);
lambda = eig(A);
[~, sira] = sort(abs(lambda));  lambda = lambda(sira);
wn   = abs(lambda);
zeta = -real(lambda) ./ wn;
fn   = wn(1:2:end) / (2*pi);      % [govde modu; tekerlek modu] Hz
zt   = zeta(1:2:end);

fprintf('\n--- Modal analiz ---\n');
fprintf('Govde modu    : fn = %6.2f Hz, zeta = %.3f\n', fn(1), zt(1));
fprintf('Tekerlek modu : fn = %6.2f Hz, zeta = %.3f\n', fn(2), zt(2));

%% 3) SIMULASYON
t = (0:1e-3:Tson).';
[x, zr, dzr] = simule(A, B, t, yol);
s = ciktilar(x, zr, dzr, p);

% Ozet
g = 9.81;
Fstatik = (p.ms + p.mu) * g;
fprintf('\n--- Simulasyon ozeti ---\n');
fprintf('Maks. govde yer degistirmesi  : %7.2f cm\n', max(abs(s.xs))*100);
fprintf('Maks. suspansiyon esnemesi    : %7.2f cm\n', max(abs(s.esneme))*100);
fprintf('Maks. govde ivmesi            : %7.2f m/s^2 (%.2f g)\n', max(abs(s.as)), max(abs(s.as))/g);
fprintf('RMS govde ivmesi (konfor)     : %7.3f m/s^2\n', rms_(s.as));
fprintf('Maks. dinamik lastik kuvveti  : %7.0f N (statik yuk %.0f N)\n', max(abs(s.Ft)), Fstatik);
if any(Fstatik + s.Ft < 0)
    fprintf('UYARI: Tekerlek yoldan kalkiyor! (temas kaybi)\n');
end

%% 4) GRAFIK 1 - Konumlar, esneme, ivme
renk.yol = [0.2 0.2 0.2]; renk.s = [0.85 0.33 0.10]; renk.u = [0 0.45 0.74];
renk.e = [0.49 0.18 0.56]; renk.a = [0.47 0.67 0.19];

figure('Name','1 - Zaman cevabi','Color','w');
subplot(3,1,1);
plot(t, zr*100, '--', 'Color', renk.yol, 'LineWidth', 1.2); hold on;
plot(t, s.xu*100, 'Color', renk.u, 'LineWidth', 1.4);
plot(t, s.xs*100, 'Color', renk.s, 'LineWidth', 1.4); grid on;
ylabel('Konum [cm]'); legend('Yol z_r','Tekerlek x_u','Govde x_s','Location','best');
title(sprintf('Zaman cevabi  (V = %.0f km/h)', yol.V*3.6));

subplot(3,1,2);
plot(t, s.esneme*100, 'Color', renk.e, 'LineWidth', 1.4); grid on;
ylabel('x_s - x_u [cm]'); title('Suspansiyon esnemesi');

subplot(3,1,3);
plot(t, s.as, 'Color', renk.a, 'LineWidth', 1.4); grid on;
ylabel('a_s [m/s^2]'); xlabel('Zaman [s]'); title('Govde ivmesi (konfor)');

%% 5) GRAFIK 2 - Hizlar ve kuvvetler
figure('Name','2 - Hizlar ve kuvvetler','Color','w');
subplot(3,1,1);
plot(t, s.vu, 'Color', renk.u, 'LineWidth', 1.3); hold on;
plot(t, s.vs, 'Color', renk.s, 'LineWidth', 1.3); grid on;
ylabel('Hiz [m/s]'); legend('Tekerlek','Govde','Location','best'); title('Dikey hizlar');

subplot(3,1,2);
plot(t, s.Fyay, 'Color', renk.u, 'LineWidth', 1.3); hold on;
plot(t, s.Fdamper, 'Color', renk.s, 'LineWidth', 1.3); grid on;
ylabel('Kuvvet [N]'); legend('Yay k_s','Damper c_s','Location','best');
title('Suspansiyon kuvvetleri');

subplot(3,1,3);
plot(t, (Fstatik + s.Ft)/1000, 'Color', renk.a, 'LineWidth', 1.3); hold on;
yline(0, 'r--', 'Temas kaybi siniri'); yline(Fstatik/1000, 'k:', 'Statik yuk');
grid on; ylabel('F_{lastik} [kN]'); xlabel('Zaman [s]');
title('Toplam lastik-yol temas kuvveti (yol tutusu)');

%% 6) GRAFIK 3 - Faz portreleri
figure('Name','3 - Faz portreleri','Color','w');
subplot(1,2,1);
plot(s.xs*100, s.vs, 'Color', renk.s, 'LineWidth', 1.2); hold on;
plot(s.xs(1)*100, s.vs(1), 'ko', 'MarkerFaceColor','g');
grid on; xlabel('x_s [cm]'); ylabel('dx_s/dt [m/s]'); title('Govde faz portresi');
subplot(1,2,2);
plot(s.xu*100, s.vu, 'Color', renk.u, 'LineWidth', 1.2); hold on;
plot(s.xu(1)*100, s.vu(1), 'ko', 'MarkerFaceColor','g');
grid on; xlabel('x_u [cm]'); ylabel('dx_u/dt [m/s]'); title('Tekerlek faz portresi');

%% 7) GRAFIK 4 - Frekans cevabi (yoldan iletkenlik)
fHz = logspace(-1, 2, 800);  w = 2*pi*fHz;
H = frekansCevabi(A, B, p, w);

figure('Name','4 - Frekans cevabi','Color','w');
basliklar = {'Govde konumu  |x_s / z_r|', 'Tekerlek konumu  |x_u / z_r|', ...
             'Govde ivmesi  |a_s / z_r|  [1/s^2]', 'Suspansiyon esnemesi  |(x_s-x_u) / z_r|'};
veri  = {H.xs, H.xu, H.as, H.esneme};
renkl = {renk.s, renk.u, renk.a, renk.e};
for k = 1:4
    subplot(2,2,k);
    loglog(fHz, abs(veri{k}), 'Color', renkl{k}, 'LineWidth', 1.4); grid on; hold on;
    xline(fn(1), 'k--', sprintf('%.1f Hz', fn(1)));
    xline(fn(2), 'k--', sprintf('%.1f Hz', fn(2)));
    title(basliklar{k}); xlabel('Frekans [Hz]'); xlim([fHz(1) fHz(end)]);
end

%% 8) GRAFIK 5 - Kutup haritasi (ozdegerler)
figure('Name','5 - Kutup haritasi','Color','w');
plot(real(lambda), imag(lambda), 'x', 'MarkerSize', 12, 'LineWidth', 2, 'Color', renk.s);
hold on; grid on; xline(0, 'k'); yline(0, 'k');
etiket = {'govde','govde','tekerlek','tekerlek'};
for k = 1:4
    text(real(lambda(k)), imag(lambda(k)), sprintf('  %s\n  \\zeta=%.2f', etiket{k}, zeta(k)));
end
xlabel('Gercel kisim [1/s]'); ylabel('Sanal kisim [rad/s]');
title('Sistem kutuplari (A matrisinin ozdegerleri)');

%% 9) GRAFIK 6 - Sonumleme katsayisi karsilastirmasi (cs taramasi)
carpan = [0.25 0.5 1 2 4];
cs_d   = p.cs * carpan;
if p.cs == 0, cs_d = [250 500 1000 2000 4000]; end
renkS  = parula(numel(cs_d) + 1);
rmsA = zeros(size(cs_d)); maxE = rmsA; rmsF = rmsA;

figure('Name','6 - cs karsilastirmasi','Color','w');
for k = 1:numel(cs_d)
    q = p; q.cs = cs_d(k);
    [Ak, Bk] = model(q);
    [xk, zk, dzk] = simule(Ak, Bk, t, yol);
    sk = ciktilar(xk, zk, dzk, q);
    rmsA(k) = rms_(sk.as); maxE(k) = max(abs(sk.esneme)); rmsF(k) = rms_(sk.Ft);
    ad = sprintf('c_s = %g', cs_d(k));
    subplot(2,2,1); plot(t, sk.xs*100, 'Color', renkS(k,:), 'LineWidth', 1.2, 'DisplayName', ad); hold on;
    subplot(2,2,2); plot(t, sk.as,     'Color', renkS(k,:), 'LineWidth', 1.2, 'DisplayName', ad); hold on;
end
subplot(2,2,1); grid on; ylabel('x_s [cm]'); xlabel('Zaman [s]'); title('Govde konumu'); legend('Location','best');
subplot(2,2,2); grid on; ylabel('a_s [m/s^2]'); xlabel('Zaman [s]'); title('Govde ivmesi');

subplot(2,2,3);
yyaxis left;  plot(cs_d, rmsA, 'o-', 'LineWidth', 1.4); ylabel('RMS govde ivmesi [m/s^2]');
yyaxis right; plot(cs_d, rmsF, 's-', 'LineWidth', 1.4); ylabel('RMS lastik kuvveti [N]');
grid on; xlabel('c_s [N.s/m]'); title('Konfor - yol tutusu odunlesimi');

subplot(2,2,4);
bar(1:numel(cs_d), maxE*100, 'FaceColor', renk.e);
set(gca, 'XTick', 1:numel(cs_d), 'XTickLabel', compose('%g', cs_d));
grid on; xlabel('c_s [N.s/m]'); ylabel('[cm]'); title('Maks. suspansiyon esnemesi');

%% 10) ISTEGE BAGLI ANIMASYON
cevap = input('\nAnimasyon gosterilsin mi? (e/h) [h]: ', 's');
if strcmpi(strtrim(cevap), 'e')
    animasyon(t, s.xs, s.xu, zr);
end


%% ===================== YEREL FONKSIYONLAR =====================

function deger = oku(mesaj, varsayilan, sifirOlabilir)
% Kullanicidan sayi okur; Enter -> varsayilan. Virgullu ondalik da kabul edilir.
    while true
        str = input(sprintf('%-36s [%g]: ', mesaj, varsayilan), 's');
        if isempty(strtrim(str))
            deger = varsayilan; return;
        end
        deger = str2double(strrep(str, ',', '.'));
        if isfinite(deger) && (deger > 0 || (sifirOlabilir && deger == 0))
            return;
        end
        fprintf('   Gecersiz deger, tekrar deneyin.\n');
    end
end

function [A, B] = model(p)
% Durum uzayi matrisleri  x' = A x + B [zr; zr']
    A = [ 0             1             0                   0;
         -p.ks/p.ms    -p.cs/p.ms     p.ks/p.ms           p.cs/p.ms;
          0             0             0                   1;
          p.ks/p.mu     p.cs/p.mu   -(p.ks+p.kt)/p.mu   -(p.cs+p.ct)/p.mu ];
    B = [ 0           0;
          0           0;
          0           0;
          p.kt/p.mu   p.ct/p.mu ];
end

function [z, dz] = yolProfili(t, yol)
% Yol yuksekligi ve turevi (t skaler veya vektor olabilir)
    tau = t - yol.t0;
    switch yol.tip
        case {1, 2}                         % tumsek / cukur (yarim kosinus)
            Tb = yol.L / yol.V;
            isaret = 1; if yol.tip == 2, isaret = -1; end
            m  = (tau >= 0) & (tau <= Tb);
            z  = isaret .* m .* (yol.h/2) .* (1 - cos(2*pi*tau/Tb));
            dz = isaret .* m .* (yol.h/2) .* (2*pi/Tb) .* sin(2*pi*tau/Tb);
        case 3                              % sinus yol
            w  = 2*pi*yol.V / yol.L;
            m  = (tau >= 0);
            z  = m .* yol.h .* sin(w*tau);
            dz = m .* yol.h .* w .* cos(w*tau);
    end
end

function [x, zr, dzr] = simule(A, B, t, yol)
    f    = @(tt, xx) A*xx + B*yolGiris(tt, yol);
    opts = odeset('MaxStep', 1e-3, 'RelTol', 1e-6, 'AbsTol', 1e-9);
    [~, x] = ode45(f, t, zeros(4,1), opts);
    [zr, dzr] = yolProfili(t, yol);
end

function u = yolGiris(t, yol)
    [z, dz] = yolProfili(t, yol);
    u = [z; dz];
end

function s = ciktilar(x, zr, dzr, p)
% Fiziksel buyuklukleri durum vektorunden hesaplar
    s.xs = x(:,1); s.vs = x(:,2); s.xu = x(:,3); s.vu = x(:,4);
    s.esneme  = s.xs - s.xu;
    s.Fyay    = p.ks * s.esneme;                       % yay kuvveti
    s.Fdamper = p.cs * (s.vs - s.vu);                  % damper kuvveti
    s.as      = -(s.Fyay + s.Fdamper) / p.ms;          % govde ivmesi
    s.Ft      = p.kt*(zr - s.xu) + p.ct*(dzr - s.vu);  % dinamik lastik kuvveti
end

function H = frekansCevabi(A, B, p, w)
% zr = Z e^{jwt} icin iletkenlik fonksiyonlari
    n = numel(w);
    H.xs = zeros(1,n); H.xu = zeros(1,n);
    for k = 1:n
        G = (1i*w(k)*eye(4) - A) \ (B * [1; 1i*w(k)]);
        H.xs(k) = G(1); H.xu(k) = G(3);
    end
    H.as     = -(w.^2) .* H.xs;
    H.esneme = H.xs - H.xu;
    H.Ft     = (p.kt + 1i*w*p.ct) .* (1 - H.xu);
end

function r = rms_(v)
    r = sqrt(mean(v.^2));
end

function animasyon(t, xs, xu, z)
% Basit 2B animasyon (hareketler gorunurluk icin buyutulur)
    olc = 3;
    figure('Name','Animasyon','Color','w');
    ax = axes; hold(ax, 'on'); axis(ax, 'equal'); axis(ax, [-1 1 -0.4 2.3]);
    title(ax, sprintf('Ceyrek arac animasyonu (hareketler %dx buyutuldu)', olc));
    yolH = plot(ax, [-1 1], [0 0], 'k', 'LineWidth', 3);
    tek  = rectangle(ax, 'Position', [-0.3 0.4 0.6 0.3], 'FaceColor', [0.3 0.3 0.3], 'Curvature', 0.3);
    gov  = rectangle(ax, 'Position', [-0.6 1.3 1.2 0.4], 'FaceColor', [0.85 0.33 0.10]);
    yT = plot(ax, nan, nan, 'b', 'LineWidth', 1.5);  dT = plot(ax, nan, nan, 'k', 'LineWidth', 1.5);
    yS = plot(ax, nan, nan, 'b', 'LineWidth', 1.5);  dS = plot(ax, nan, nan, 'k', 'LineWidth', 1.5);
    txt = text(ax, -0.95, 2.15, '', 'FontSize', 11);
    idx = round(linspace(1, numel(t), min(500, numel(t))));
    for k = idx
        if ~isvalid(ax), return; end
        yz = olc*z(k); yu = 0.4 + olc*xu(k); ys = 1.3 + olc*xs(k);
        set(yolH, 'YData', [yz yz]);
        set(tek, 'Position', [-0.3 yu 0.6 0.3]);
        set(gov, 'Position', [-0.6 ys 1.2 0.4]);
        [px, py] = yayCiz(-0.12, yz, yu);       set(yT, 'XData', px, 'YData', py);
        [px, py] = damperCiz(0.12, yz, yu);     set(dT, 'XData', px, 'YData', py);
        [px, py] = yayCiz(-0.3, yu + 0.3, ys);  set(yS, 'XData', px, 'YData', py);
        [px, py] = damperCiz(0.3, yu + 0.3, ys); set(dS, 'XData', px, 'YData', py);
        set(txt, 'String', sprintf('t = %.2f s', t(k)));
        drawnow; pause(0.01);
    end
end

function [px, py] = yayCiz(x, y1, y2)
    n  = 6;
    py = linspace(y1, y2, 2*n + 2);
    px = x + 0.06 * [0, repmat([1 -1], 1, n), 0];
end

function [px, py] = damperCiz(x, y1, y2)
    m = (y1 + y2) / 2;  d = 0.05;
    px = [x x NaN x-d x-d x+d x+d NaN x x NaN x-0.04 x+0.04];
    py = [y1 m-0.08 NaN m+0.06 m-0.08 m-0.08 m+0.06 NaN y2 m NaN m m];
end