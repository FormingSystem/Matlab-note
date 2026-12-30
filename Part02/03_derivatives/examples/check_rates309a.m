function [blocks,outputs,logText] = check_rates309a()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '首行是瞬时变化率，第二行是随后一秒的体积增量，两行的单位不同。'
        '半径从 6 增到 12 毫米，两行面积增长率之比由末行单独给出。'
        '先用边长平方核对输入面积。末行故意把面积当边长，仍能输出一个数。'
        '前两行分别用半径与直径计算，第三行误用直径代替半径。'
        '首行给面积增长率，后两行比较面积与半径各自的相对增长率。'
        '长边和宽边伸长分别产生一项面积变化率，末行是两项之和。'
        '同一液位速度用两种长度单位表示，末行将面积和液位速度换回流量。'
        '首行单列共同的角度贡献，下方三行分别对应仅转动、一杆伸长、两杆伸长。'
        '两个点都通过椭圆方程检查，随后两行分别给第一点的横向速度和第二点的纵向速度。'
        '保留竖直分量的负号时约束余项为零。取绝对值后，同一位置不再满足速度关系。'
        '引力本身为正，两种形式算出的时间导数均为负。长度用千米，升高速率用千米每秒。'
        '横纵坐标的乘积为 18 平方厘米。两种计算都得到正的横向速度。'
        '航向不变，越站前接近雷达站，越站后远离。斜距相同时，两次斜距变化率符号相反。'
        '首行给带符号的直径变化率，第二行取其大小，末行用半径变化率独立核对。'
        '影尖到灯脚的距离与影长相差一个板底位置，两项变化率相差一个板底速度。'
        '首行是中午同一时刻的水平距离、竖直距离和斜距。末行合并两个方向的作用。'
    };
    expected = {
        'dV/dt = 180.000 mm^3/s gain = 191.016 mm^3'
        'r_mm dA_mm^2/s 6 18.8496 12 37.6991 ratio = 2.0'
        'x = 9.0 mm back = 81.0 mm^2 dA/dt = 4.50 mm^2/s wrong = 40.50'
        'via r = 904.7787 mm^3/s via D = 904.7787 mm^3/s wrong = 3619.1147'
        'dS/dt = 30.1593 cm^2/min area = 0.066667 /min radius = 0.033333 /min'
        'length = 9.60 mm^2/s width = 7.50 mm^2/s total = 17.10 mm^2/s'
        'rise = 0.047746 m/min rise = 47.746 mm/min back = 24.00 L/min'
        'angle = 0.600000 cm^2/min rods total 0.000000 0.600000 0.346410 0.946410 1.385641 1.985641'
        'curve = 72 72 dx1 = -1.50 cm/s dy2 = +2.00 cm/s'
        'dz = -2.333333 mm/s signed = 0.00 mm^2/s using abs = 28.00 mm^2/s'
        'W = 640.00 N dW = -0.355556 N/s alt = -0.355556 N/s'
        'xy = 18.0 cm^2 dx = +1.00 cm/s alt = +1.00 cm/s'
        'x = 4.0 km after = +360.0 km/h before = -360.0 km/h'
        'dD = -0.250 mm/min speed = 0.250 mm/min dr = -0.125 mm/min'
        'tip = 8.00 m shadow = 2.00 m tip rate = 1.20 m/s growth = 0.30 m/s'
        'x y s = 24 32 40 km east = -10.8 km/h north = +12.8 km/h total = +2.0 km/h'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'rates309a.m'),notes,expected, ...
        '第二篇 3.9　相关变化率　练习 R01～R16',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('RATES309A_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    % evalc 写入的变量须先声明，避免 MATLAB 把 area 等名字解析为函数。
    [A, D, H, R, S, W, W0, a] = deal([]);
    [alt, areaM2, b, badSum, dA, dD, dS, dV] = deal([]);
    [dW, da, db, dell, dh, dr, ds, dt] = deal([]);
    [dx, dx1, dx2, dy, dy1, dy2, dz, ell] = deal([]);
    [gain, h, okSum, p, q, r, s, t] = deal([]);
    [th, u, v, v1, v2, w, x, x1] = deal([]);
    [x2, y, y1, y2, z] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(dV==180 && abs(gain-191.016)<1e-10 && gain>dV*dt)
            assert(abs(gain-(dV*dt+3*x*(dx*dt)^2+(dx*dt)^3))<1e-10)
        case 2
            assert(isequal(size(dA),[1 2]) && max(abs(dA/pi-[6 12]))<1e-12)
            assert(dA(2)==2*dA(1) && r(2)^2==4*r(1)^2)
        case 3
            assert(x==9 && x^2==A && dA==4.5 && 2*A*dx~=dA)
        case 4
            assert(abs(v1-288*pi)<1e-10 && abs(v1-v2)<1e-10 && dD==1)
            assert(abs(4*pi*D^2*dr/v1-4)<1e-12)
        case 5
            assert(abs(dS/pi-9.6)<1e-12 && abs(dS/S-1/15)<1e-12 && abs(dr/r-1/30)<1e-12)
        case 6
            assert(max(abs([p q dA]-[9.6 7.5 17.1]))<1e-12 && p>q)
            assert(abs(dA/(a*b)-(da/a+db/b))<1e-12)
        case 7
            assert(abs(dh-0.15/pi)<1e-13 && abs(1000*areaM2*dh-24)<1e-11)
        case 8
            assert(isequal(size(dA),[1 3]) && abs(v-0.6)<1e-12)
            assert(max(abs(dA-[0.6 0.6+sqrt(3)/5 0.6+4*sqrt(3)/5]))<1e-12)
            assert(abs(dA(3)-dA(2)-0.6*sqrt(3))<1e-12)
        case 9
            assert(isequal(4*x.^2+9*y.^2,[72 72]) && dx1==-1.5 && dy2==2)
            assert(all(4*x.*[dx1 dx2]+9*y.*[dy1 dy2]==0))
        case 10
            assert(x^2+y^2+z^2==49 && abs(dz+7/3)<1e-13)
            assert(abs(okSum)<1e-12 && abs(badSum-28)<1e-12)
        case 11
            assert(abs(W-640)<1e-10 && dh==2)
            assert(abs(dW+16/45)<1e-12 && abs(alt-dW)<1e-12)
        case 12
            assert(x*y==18 && dx==1 && alt==1 && dx*y+x*dy==0 && dy<0)
        case 13
            assert(x==4 && x^2+h^2==s^2 && ds==360 && x*(-dx)/s==-360)
        case 14
            assert(abs(dD+0.25)<1e-12 && abs(dr+0.125)<1e-12)
            assert(abs(dD-2*dr)<1e-12 && abs(8*pi*r*dr-dS)<1e-12)
        case 15
            assert(max(abs([s ell ds dell]-[8 2 1.2 0.3]))<1e-12)
            assert(abs(H*ell-h*s)<1e-12 && abs(H*dell-h*ds)<1e-12)
        case 16
            assert(isequal([x y s],[24 32 40]) && abs(ds-2)<1e-12)
            assert(abs(2*s*ds-(-2160+1160*t))<1e-11 && (s-60)/t==-10)
    end
end
