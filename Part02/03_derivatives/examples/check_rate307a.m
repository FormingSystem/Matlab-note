function [blocks,outputs,logText] = check_rate307a()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '先在速度换号处切开。逐段算位置差的绝对值，路程是 46 m，位移是负 18 m。'
        '2 s 后向原点返回，到 6 s 时仍在正半轴。回程为 0.8 m。'
        '一个周期终点和起点重合。两次反向之间单独走了 4 m。'
        '前两秒向右，随后向左。用未舍入的位置相减，再把各段长度相加。'
        '两列各为速度乘加速度。正值表示速率增大，负值表示速率减小。'
        '甲、乙的加速度相同，速度却不同。乙在 2 s 瞬时静止，前后都向右。'
        '第一段穿过零速度，另有一整段停在原处。两者持续时间不同。'
        '每一行给出两个端点之间的加速度。四个内折点的左右斜率均不相等。'
        '高度在 2 s 达到最大。同样高 32 m 的两次记录中，速度方向相反。'
        '同一个高度既能在上行途中到达，也能在下行途中到达。'
        '两个通过时刻之和是 6 s，分别位于最高点时刻的两侧。'
        '首行是初始时刻。第二行加速度的负零是近似根代回后再舍入的显示。'
        '面积增量比估计多出 0.0064 平方毫米，对应角上的小正方形。'
        '三条棱都加长 0.1 mm，近似增量漏掉了棱边和顶角的体积。'
        '末列是区间平均变化率减去起点导数。终点越靠近起点，差越小。'
        '半径每秒增加 25 mm。右列用中列未舍入的值乘 25，再保留两位小数。'
        '第三列用原面积的中心差商检查第二列。半径翻倍，面积对半径的导数也翻倍。'
        '半径区间收窄时，中列越来越接近半径 4 微米处的球面面积。'
        '中列是从左端累计的质量。末列是对应位置的线密度，两端按单侧计算。'
        '向外排出取正。末列是排出速率 −dV/dt，单位为 L/min。'
        '时间按秒，电荷按毫库仑。中心差商比精确电流大 0.0001 mA。'
        '力的大小按距离平方的倒数缩放。末两列验证斜率按距离立方的倒数缩放。'
    };
    expected = {
        't s 0.0 0.00000 1.0 7.00000 5.0 -25.00000 6.0 -18.00000 distance = 46.00000 v(3)=-12.00000 a(1)=-12.00000'
        't s 0.0 0.00000 2.0 2.00000 6.0 1.20000 distance = 2.80000 v(3)=-0.23669 a(1)=-1.40800'
        't s 0.0 0.00000 1.5 2.00000 4.5 -2.00000 6.0 0.00000 distance = 8.00000 v(3)=-2.09440 a(1)=-1.89941'
        't s 0.0 0.00000 2.0 0.54134 6.0 0.08924 distance = 0.99345 v(3)=-0.14936 a(1)=-0.36788'
        't pA pB 0.5 3.75 0.75 1.5 -3.75 -0.75 2.5 -5.25 3.75 3.5 11.25 26.25'
        't vA vB a 0.5 3.75 6.75 -9.0 1.5 -2.25 0.75 -3.0 2.0 -3.00 0.00 0.0 2.5 -2.25 0.75 3.0 3.5 3.75 6.75 9.0'
        'cross = 1.0 s rest = 4.0 to 6.0 s'
        'from to a 0 2 2.0 2 3 0.0 3 4 -2.0 4 6 0.0 6 8 -1.0 jumps = 4'
        't height v 1 32.000 8 2 36.000 0 3 32.000 -8 5 0.000 -24'
        'peak = 20 m t H v 1 15 10 3 15 -10'
        'v(2) = 4 m/s t H v 1 10 8 5 10 -8'
        't v a 0.0000 9.000 -12.000 2.4142 -33.627 -0.000 3.7913 9.000 69.495'
        'slope = 24.00 estimate = 1.9200 actual = 1.9264 miss = 0.0064'
        'slope = 48.00 half area = 48.00 estimate = 4.800 actual = 4.921'
        'end avg excess 4.00 21.9911 3.1416 3.20 19.4779 0.6283 3.01 18.8810 0.0314 slope = 18.8496'
        't dA/dr dA/dt 1 157.08 3926.99 2 314.16 7853.98 4 628.32 15707.96'
        'r slope check 5 125.6637 125.6637 10 251.3274 251.3274 15 376.9911 376.9911'
        'end avg excess 6.00 318.3481 117.2861 4.50 227.2419 26.1799 4.05 203.5857 2.5237 area = 201.0619'
        'x mass density 0 0 15 1 10 6 2 14 3 3 18 6 5 50 30'
        't V dV/dt out 0 900 -60 60 5 625 -50 50 10 400 -40 40 20 100 -20 20 30 0 -0 0'
        't I check 0.5 8.7500 8.7501 1 5.0000 5.0001 2 2.0000 2.0001 3 5.0000 5.0001'
        'r F dF/dr check 9 18.00 -4.0000 -4.0000 6 40.50 -13.5000 -13.5000'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'rate307a.m'),notes,expected, ...
        '第二篇 3.7　自然科学和社会科学中的变化率　练习 V01～V22',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('RATE307A_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    evalc(code);
    switch index
        case {1,2,3,4}
            assert(t(1)==0 && t(end)==6 && all(diff(t)>0))
            assert(all(abs(v(t(2:end-1)))<1e-12))
            mid = (t(1:end-1)+t(2:end))/2;
            assert(isequal(sign(v(mid)),sign(diff(x))))
            assert(sum(abs(diff(x)))>abs(x(end)-x(1)))
            probe = [0.25 1.75 2.5 3.5 4.25 5.75];
            h = 1e-5;
            dv = (s(probe+h)-s(probe-h))/(2*h);
            da = (v(probe+h)-v(probe-h))/(2*h);
            assert(max(abs(dv-v(probe)))<1e-7 && max(abs(da-a(probe)))<1e-7)
        case 5
            assert(isequal(sign(p),[1 -1 -1 1;1 -1 1 1]))
        case 6
            assert(isequal(v(:,3),[-3;0]) && a(3)==0)
            assert(isequal(sign(v.*a),[-1 1 0 -1 1;-1 -1 0 1 1]))
        case 7
            assert(z==1 && idx==4 && v(1)*v(2)<0)
        case 8
            assert(isequal(a,[2 0 -2 0 -1]) && all(diff(a)~=0))
        case 9
            assert(numel(land)==1 && abs(H(land))<1e-10 && v(land)<0)
            assert(v(2)==0 && H(2)>H(1) && H(2)>H(3))
        case {10,11}
            goal = [15 10];
            assert(all(abs(H(u)-goal(index-9))<1e-10) && v(u(1))>0 && v(u(2))<0)
            assert(abs(v(u(1))+v(u(2)))<1e-10)
        case 12
            assert(max(abs(t-[0 1+sqrt(2) (3+sqrt(21))/2]))<1e-10)
            assert(max(abs(polyval(v,t([1 3]))-9))<1e-10 && abs(polyval(a,t(2)))<1e-10)
        case 13
            assert(abs(exact-est-h^2)<1e-12)
        case 14
            assert(abs(exact-d*h-3*x*h^2-h^3)<1e-12)
        case 15
            assert(max(abs(m-d-pi*(b-r)))<1e-11)
        case 16
            assert(max(abs(p./t-1250*pi))<1e-10)
        case 17
            assert(max(abs(c-d))<1e-10)
        case 18
            assert(max(abs(m-(4*pi/3)*(b.^2+b*r+r^2)))<1e-10)
        case 19
            assert(isequal(d,[15 6 3 6 30]) && M(0)==0 && M(5)==50)
        case 20
            assert(V(1)==900 && V(end)==0 && all(diff(d)>0) && d(end)==0)
        case 21
            assert(all(abs(c-I-h^2)<1e-10) && min(I)==2)
        case 22
            assert(abs(d(2)/d(1)-(9/6)^3)<1e-12 && max(abs(c-d))<1e-6)
    end
end
