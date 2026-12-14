# MATLAB Orbit Propagator

2체 문제 궤도 전파기를 RK4로 직접 구현하고, 에너지 보존과 수렴 차수로 검증한 개인 프로젝트이다. 라이브러리 적분기는 쓰지 않았다.

## Files
- `twobody_rhs.m`: 2체 운동방정식 (km, s 단위)
- `twobody_j2_rhs.m`: J2 섭동을 포함한 운동방정식
- `rk4_step.m`: RK4 한 스텝
- `main_day1.m`: 한 주기 전파와 궤도 그림
- `verify_energy.m`, `verify_convergence.m`, `verify_convergence_pos.m`: 검증 스크립트
- `verify_j2_raan.m`: J2에 의한 RAAN 세차율 검증
- `cw_analytic.m`, `verify_cw.m`: CW 상대운동 해석해와 비선형 비교

## Verification
설정: 반경 7000 km 원궤도, 지구 μ = 398600.4418 km³/s²

**1. 에너지 보존** (h = 10 s, 10주기)
(기존 문단 그대로)
![energy error](energy_error.png)

**2. 수렴 차수 (에너지 오차)**
(기존 문단 그대로)
![energy convergence](convergence.png)

**3. 수렴 차수 (위치 오차, 해석해와 비교)**
(기존 문단 그대로)
![position convergence](convergence_pos.png)

**4. J2 섭동과 RAAN 세차율**
(쓴 문단 그대로, "순간값 때문으로 보인다.")
![RAAN drift](j2_raan.png)

**5. CW 상대운동 (선형 근사 vs 비선형 전파)**
- 기준 위성 주위의 LVLH 좌표계에서 가까운 두 위성의 상대운동을 CW 방정식 해석해(`cw_analytic.m`)로 계산
- 같은 초기 조건으로 두 위성을 RK4로 각각 전파해 LVLH로 변환한 결과와 비교(`verify_cw.m`)
- x0 = 1 km: 두 결과가 한 바퀴 동안 구분되지 않을 만큼 일치
- 1 km 위에서 상대속도가 0이면 바퀴마다 37.7 km 뒤처진다. 높은 궤도일수록 각속도가 느려서 같은 시간에 덜 돌기 때문이다.
- 표류 항이 0이 되는 조건(vy0 = -2n·x0)에서는 2:1 닫힌 타원이 된다.

![CW vs nonlinear](cw_compare.png)

CW 방정식은 2학년 학부 수업 범위를 넘어 자료를 보며 공부했고, 유도가 아닌 구현과 검증에 집중했다.

## Notes
처음 반복문을 실행했을 때 위성이 제자리에 있었다. (기존 문단 그대로)

## Next
- 두 위성이 움직이는 애니메이션 GIF
- x0를 키웠을 때 선형 근사 오차 분석
- 교수님 논문 리뷰