mu = 398600.4418; r0 = 7000; n = sqrt(mu/r0^3);
v = sqrt(mu/r0); T = 2*pi/n; h = 10;
x0 = 100;                                   % 초기 반경 방향 오프셋 (km)

yc = [r0; 0; 0; 0; v; 0];                 % 기준 위성
yd = [r0+x0; 0; 0; 0; v - n*x0; 0];       % deputy
rel0 = [x0; 0; 0; 0; -2*n*x0; 0];         % CW 초기 상대상태

N = round(3*T/h);
rel_nl = zeros(3, N+1);
rel_cw = zeros(3, N+1);
Rc = zeros(3, N+1);
Rd = zeros(3, N+1);
for k = 1:N+1
    t = (k-1)*h;
    rc = yc(1:3); vc = yc(4:6); rd = yd(1:3);

    xh = rc / norm(rc);
    zh = cross(rc, vc) / norm(cross(rc, vc));
    yh = cross(zh, xh);

    rel_nl(:,k) = [xh yh zh]' * (rd - rc);   % 비선형 결과
    rel_cw(:,k) = cw_analytic(rel0, n, t);   % CW 해석해
    Rc(:,k) = rc;
    Rd(:,k) = rd;

    yc = rk4_step(@twobody_rhs, t, yc, h);
    yd = rk4_step(@twobody_rhs, t, yd, h);
    
end

Re = 6378.137;
fig = figure('Color', 'w', 'Position', [100 100 1100 520]);
th = linspace(0, 2*pi, 200);

ax1 = subplot(1,2,1); hold(ax1, 'on'); axis(ax1, 'equal'); grid(ax1, 'on');
fill(ax1, Re*cos(th), Re*sin(th), [0.75 0.88 0.97], 'EdgeColor', 'none'); %지구
plot(ax1, r0*cos(th), r0*sin(th), ':', 'Color', [0.6 0.6 0.6]);
pc = plot(ax1, Rc(1,1), Rc(2,1), 'bo', 'MarkerFaceColor', 'b');
pd = plot(ax1, Rd(1,1), Rd(2,1), 'ro', 'MarkerFaceColor', 'r');
xlim(ax1, [-8000 8000]); ylim(ax1, [-8000 8000]); title(ax1, 'ECI (고정 좌표계)');

ax2 = subplot(1,2,2); hold(ax2, 'on'); axis(ax2, 'equal'); grid(ax2, 'on');
plot(ax2, 0, 0, 'k*', 'MarkerSize', 10);
lcw = plot(ax2, rel_cw(1,1), rel_cw(2,1), 'b-');
lnl = plot(ax2, rel_nl(1,1), rel_nl(2,1), 'r--');
dcw = plot(ax2, rel_cw(1,1), rel_cw(2,1), 'bo', 'MarkerFaceColor', 'b');
dnl = plot(ax2, rel_nl(1,1), rel_nl(2,1), 'ro', 'MarkerFaceColor', 'r');
xlim(ax2, [-160 160]); ylim(ax2, [-300 300]);
xlabel(ax2, 'x: 바깥 (km)'); ylabel(ax2, 'y: 진행 (km)'); title(ax2, 'LVLH (chief 기준)');

skip = 12;
for k = 1:skip:N+1
    set(pc, 'XData', Rc(1,k), 'YData', Rc(2,k));
    set(pd, 'XData', Rd(1,k), 'YData', Rd(2,k));
    set(lcw, 'XData', rel_cw(1,1:k), 'YData', rel_cw(2,1:k));
    set(lnl, 'XData', rel_nl(1,1:k), 'YData', rel_nl(2,1:k));
    set(dcw, 'XData', rel_cw(1,k), 'YData', rel_cw(2,k));
    set(dnl, 'XData', rel_nl(1,k), 'YData', rel_nl(2,k));
    sgtitle(sprintf('t = %.2f 바퀴', (k-1)*h/T));
    drawnow;

    frame = getframe(fig);
    [A, map] = rgb2ind(frame2im(frame), 256);
    if k == 1
        imwrite(A, map, 'cw_animation.gif', 'gif', 'LoopCount', inf, 'DelayTime', 0.04);
    else
        imwrite(A, map, 'cw_animation.gif', 'gif', 'WriteMode', 'append', 'DelayTime', 0.04);
    end

end
