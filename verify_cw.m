mu = 398600.4418; r0 = 7000; n = sqrt(mu/r0^3);
v = sqrt(mu/r0); T = 2*pi/n; h = 10;
x0 = 1;                                   % 초기 반경 방향 오프셋 (km)

yc = [r0; 0; 0; 0; v; 0];                 % 기준 위성
yd = [r0+x0; 0; 0; 0; v - n*x0; 0];       % deputy
rel0 = [x0; 0; 0; 0; -2*n*x0; 0];         % CW 초기 상대상태

N = round(T/h);
rel_nl = zeros(3, N+1);
rel_cw = zeros(3, N+1);

for k = 1:N+1
    t = (k-1)*h;
    rc = yc(1:3); vc = yc(4:6); rd = yd(1:3);

    xh = rc / norm(rc);
    zh = cross(rc, vc) / norm(cross(rc, vc));
    yh = cross(zh, xh);

    rel_nl(:,k) = [xh yh zh]' * (rd - rc);   % 비선형 결과
    rel_cw(:,k) = cw_analytic(rel0, n, t);   % CW 해석해

    yc = rk4_step(@twobody_rhs, t, yc, h);
    yd = rk4_step(@twobody_rhs, t, yd, h);
end

plot(rel_cw(1,:), rel_cw(2,:)); hold on
plot(rel_nl(1,:), rel_nl(2,:), '--'); axis equal; grid on
xlabel('x (km)'); ylabel('y (km)')
legend('CW', 'nonlinear')

exportgraphics(gcf, 'cw_compare.png');