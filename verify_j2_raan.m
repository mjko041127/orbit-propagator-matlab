clear; clc; close all;

mu = 398600.4418; J2 = 1.08263e-3; Re = 6378.137;
r0 = 7000;
inc = deg2rad(45);
v0 = sqrt(mu/r0);
y0 = [r0; 0; 0; 0; v0*cos(inc); v0*sin(inc)];

h = 10;
days = 5;
N = round(days*86400/h);

Y = zeros(6, N+1);
Y(:, 1) = y0;
t = 0;
for k = 1:N
    Y(:, k+1) = rk4_step(@twobody_j2_rhs, t, Y(:, k), h);
    t = t + h;
end

tvec = (0:N) * h;

%RAAN: 각운동량 벡터 hv = r*v에서 계산
RAAN = zeros(1, N+1);
for k = 1:N+1
    hv = cross(Y(1:3, k), Y(4:6,k));
    RAAN(k) = atan2(hv(1), -hv(2));
end

RAAN = unwrap(RAAN);

p = polyfit(tvec, RAAN, 1);
rate_num = p(1);

n = sqrt(mu/r0^3);
rate_th = -1.5 * J2 * (Re/r0)^2 * n * cos(inc);

fprintf('수치 세차율 = %.4f deg/day\n', rad2deg(rate_num)*86400);
fprintf('해석식 세차율 = %.4f deg/day\n', rad2deg(rate_th)*86400);
fprintf('상대 차이 = %.2f %%\n', 100*(rate_num - rate_th)/rate_th);

plot(tvec/86400, rad2deg(RAAN)); grid on;
xlabel('time [days]'); ylabel('RAAN [deg]');
title('RAAN drift due to J2 (i = 45 deg)');
saveas(gcf, 'j2_raan.png');