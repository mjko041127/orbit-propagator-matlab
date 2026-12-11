function dy = twobody_j2_rhs(t, y)
% 2체 + J2 섭동. y = [r; v] (6x1), 단위 km, km/s
mu = 398600.4418;
J2 = 1.08263e-3;
Re = 6378.137;

r  = y(1:3);
v  = y(4:6);
rn = norm(r);
z2 = (r(3)/rn)^2;

a_grav = -mu * r / rn^3;

k = -1.5 * J2 * mu * Re^2 / rn^5;
a_J2 = k * [ r(1)*(1 - 5*z2);
             r(2)*(1 - 5*z2);
             r(3)*(3 - 5*z2) ];

dy = [v; a_grav + a_J2];
end