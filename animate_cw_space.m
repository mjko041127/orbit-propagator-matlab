% ===== 1부: 계산 (2D 버전과 같음) =====
mu = 398600.4418; r0 = 7000; n = sqrt(mu/r0^3);
v = sqrt(mu/r0); T = 2*pi/n; h = 10;
x0 = 100;                                  % 초기 반경 방향 오프셋 (km)

yc = [r0; 0; 0; 0; v; 0];                  % 기준 위성
yd = [r0+x0; 0; 0; 0; v - n*x0; 0];        % deputy
rel0 = [x0; 0; 0; 0; -2*n*x0; 0];          % CW 초기 상대상태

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

% ===== 2부: 3D 우주 느낌 애니메이션 =====
Re = 6378.137;
fig = figure('Color', 'k', 'Position', [100 100 1100 520]);   % ← 3D: 배경 검정
th = linspace(0, 2*pi, 200);

% 왼쪽: 우주에서 본 모습 (3D)
ax1 = subplot(1,2,1); hold(ax1, 'on'); axis(ax1, 'equal'); axis(ax1, 'off');   % ← 3D
[sx, sy, sz] = sphere(60);                                    % 단위 구
surf(ax1, Re*sx, Re*sy, Re*sz, 'FaceColor', [0.1 0.35 0.75], ...
     'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'AmbientStrength', 0.4);  % ← 3D: 지구
light('Parent', ax1, 'Position', [1 0.5 1], 'Style', 'infinite');              % ← 3D: 조명

rng(1); st = (rand(3,600) - 0.5) * 16000;                     % ← 3D: 별 (무작위 점)
st = st(:, vecnorm(st) > 7500);                               % 궤도 안쪽에는 안 찍음
plot3(ax1, st(1,:), st(2,:), st(3,:), '.', 'Color', 'w', 'MarkerSize', 3);

plot3(ax1, r0*cos(th), r0*sin(th), 0*th, ':', 'Color', [0.6 0.6 0.6]);        % 궤도
pc = plot3(ax1, Rc(1,1), Rc(2,1), Rc(3,1), 'o', 'MarkerSize', 9, ...
           'MarkerFaceColor', 'c', 'MarkerEdgeColor', 'c');                   % chief
pd = plot3(ax1, Rd(1,1), Rd(2,1), Rd(3,1), 'o', 'MarkerSize', 9, ...
           'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'r');                   % deputy
xlim(ax1, [-8000 8000]); ylim(ax1, [-8000 8000]); zlim(ax1, [-8000 8000]);
view(ax1, 30, 25);                                            % ← 3D: 보는 각도
title(ax1, 'ECI', 'Color', 'w');

% 오른쪽: chief에 올라탄 LVLH (검은 배경)
ax2 = subplot(1,2,2); hold(ax2, 'on'); axis(ax2, 'equal'); grid(ax2, 'on');
plot(ax2, 0, 0, '*', 'Color', 'w', 'MarkerSize', 10);         % chief (원점)
lcw = plot(ax2, rel_cw(1,1), rel_cw(2,1), '-', 'Color', 'c');                 % CW 꼬리
lnl = plot(ax2, rel_nl(1,1), rel_nl(2,1), '--', 'Color', 'r');                % 비선형 꼬리
dcw = plot(ax2, rel_cw(1,1), rel_cw(2,1), 'o', 'MarkerFaceColor', 'c', 'MarkerEdgeColor', 'c');
dnl = plot(ax2, rel_nl(1,1), rel_nl(2,1), 'o', 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'r');
xlim(ax2, [-160 160]); ylim(ax2, [-300 300]);
set(ax2, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', 'w');       % ← 3D
xlabel(ax2, 'x: 바깥 (km)', 'Color', 'w'); ylabel(ax2, 'y: 진행 (km)', 'Color', 'w');
title(ax2, 'LVLH (chief 기준)', 'Color', 'w');
legend(ax2, [lcw lnl], {'CW', 'nonlinear'}, 'Location', 'southwest', ...
       'TextColor', 'w', 'Color', 'k', 'EdgeColor', 'w');

skip = 12;                                  % 12걸음마다 한 프레임
for k = 1:skip:N+1
    set(pc, 'XData', Rc(1,k), 'YData', Rc(2,k), 'ZData', Rc(3,k));            % ← 3D: z도 갱신
    set(pd, 'XData', Rd(1,k), 'YData', Rd(2,k), 'ZData', Rd(3,k));            % ← 3D
    set(lcw, 'XData', rel_cw(1,1:k), 'YData', rel_cw(2,1:k));
    set(lnl, 'XData', rel_nl(1,1:k), 'YData', rel_nl(2,1:k));
    set(dcw, 'XData', rel_cw(1,k), 'YData', rel_cw(2,k));
    set(dnl, 'XData', rel_nl(1,k), 'YData', rel_nl(2,k));
    view(ax1, 30 + 0.4*(k-1)/skip, 25);                                       % ← 3D: 카메라 천천히 회전
    sgtitle(sprintf('t = %.2f 바퀴', (k-1)*h/T), 'Color', 'w');
    drawnow;

    frame = getframe(fig);
    [A, map] = rgb2ind(frame2im(frame), 256);
    if k == 1
        imwrite(A, map, 'cw_animation_space.gif', 'gif', 'LoopCount', inf, 'DelayTime', 0.04);
    else
        imwrite(A, map, 'cw_animation_space.gif', 'gif', 'WriteMode', 'append', 'DelayTime', 0.04);
    end
end