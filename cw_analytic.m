function rel = cw_analytic(rel0, n, t)
% rel0 : [x0; y0; z0; vx0; vy0; vz0]
% n : 기준 궤도 각속도(rad/s)
% t : 시간(s), 스칼라

x0 = rel0(1); y0 = rel0(2); z0 = rel0(3);
vx0 = rel0(4); vy0 = rel0(5); vz0 = rel0(6);
s = sin(n*t); c = cos(n*t);

x = (4 - 3*c)*x0 + s/n*vx0 + 2*(1-c)/n*vy0;
y = 6*(s-n*t)*x0 + y0 -2*(1 - c)/n*vx0 + (4*s - 3*n*t)/n*vy0;
z = z0*c + vz0/n*s;

rel = [x; y; z];
end