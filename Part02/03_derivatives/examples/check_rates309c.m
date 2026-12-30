function [blocks,outputs,logText] = check_rates309c()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '首列是秒数，第二列是斜距，末列是斜距变化率。起始时刻两台设备都在移动。'
        '两行对应两根不同长度的分针。末行比较每分钟扫过的面积。'
        '后两行是同一个角速度。负号表示梯子与地面之间的锐角正在变小。'
        '按行把高度与同一时刻的水平距离配对。末列越来越负，表示下降得越来越快。'
        '首行为体积变化率。后两行是每分钟的相对变化率，大小相等，方向相反。'
        '首行按半容量求根，次行按半深试算。中间一列用原体积公式核对装满的比例。'
        '先读等效阻值。下面两行只交换两路阻值变化率，末列是每秒变化的欧姆数。'
        '第一行按题给的幂次计算，第二行改用恒温模型。体积的增加率均为正。'
        '按题面顺序先算第 12 秒，再算第 6 秒。间距不同，增加率相同。'
        '前两行是质量，后两行是质量变化率。两段关系使用同一时刻的体重。'
        '角度和角速度都已换成弧度制。末行是两个自由端的间距增加率。'
        '先读两段直绳长，再读水平距离。末两行分别是左绳长和右侧水平距离的变化率。'
        '第二行是斜距变化率，第三行是仰角变化率，第四行把两项换回线速度来检验。'
        '光斑经过垂足和右侧刻度时角速度相同。后两列用不同的时间单位表示线速度。'
        '第一行是水平距离，后两行是同一水平速率。仰角减小，水平距离却在增大。'
        '左右两个位置具有相同的高度。第一行上升，第二行下降，竖直分量的符号相反。'
        '前两行是相对雷达的位置，第三行是斜距，末行是斜距变化率。'
        '前两行是甲相对乙的速度分量。第三行为间距，末行为间距变化率。'
        '两行对应同一距离的两个位置，末列为正表示远离，为负表示接近。'
        '两针角速度之差为负。末行的负号说明针尖间的距离也正在减小。'
        '首列为半径，中列为体积变化率，末列为半径变化率。三行数值只用于检验。'
    };
    expected = {
        't_s dist_m rate_m/s 0 20.00 0.000 3 25.00 3.000'
        'r_cm cm^2/min 3 0.471239 6 1.884956 ratio = 4.0'
        'height = 8.0 m rate = -0.05000 rad/s rate = -2.86479 deg/s'
        'y_m x_m dy_m/s 8.00 6.000000 -0.30000 2.00 9.797959 -1.95959 0.20 9.998000 -19.99600 0.02 9.999980 -199.99960'
        'dV = -45.00 cm^3/min dP/P = 0.100 /min dV/V = -0.100 /min'
        'h_cm frac cm/min 13.054 0.5000 1.08591 10.000 0.3125 1.27324'
        'R = 75.00 ohm d1 d2 dR (ohm/s) 0.8 0.4 0.4750 0.4 0.8 0.2750'
        'k cm^3/min 1.4 50.000 1.0 70.000'
        't_s gap_cm cm/s 12 52.307 4.3589 6 26.153 4.3589'
        'W = 204.800 g B = 0.414888 g dW = 32.0000 g/year dB = 0.0453784 g/year'
        'gap = 13.0000 cm omega = 0.052360 rad/s rate = 0.241661 cm/s'
        'AP, PB = 130 150 cm QB = 90 cm AP rate = 1.50 cm/s QB rate = -2.50 cm/s'
        'range = 30.00 m range rate = 3.00 m/s tilt rate = 0.133333 rad/s speed = 5.00 m/s'
        'x_m m/min m/s 0 150.7964 2.5133 6 235.6194 3.9270'
        'x = 2.59808 km speed = 1.570796 km/min speed = 94.2478 km/h'
        'x_m dh_m/s 5.2915 0.184708 -5.2915 -0.184708'
        'x = 3.46410 km y = 3.50000 km range = 4.92443 km rate = 115.74946 km/h'
        'east = 3.1716 km/h north = -2.8284 km/h gap = 1.41652 km rate = 4.24957 km/h'
        'sin ds_m/s 0.95394 5.723635 -0.95394 -5.723635'
        'gap = 10.440307 mm omega = -0.095993 rad/min rate = -0.668862 mm/min'
        'r_mm mm^3/min mm/min 2 1.50796 0.03000 4 6.03186 0.03000 7 18.47256 0.03000'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'rates309c.m'),notes,expected, ...
        '第二篇 3.9　相关变化率　练习 R33～R53',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('RATES309C_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    % evalc 写入的变量须先声明，避免 MATLAB 把 area 等名字解析为函数。
    [A, B, L, P, R, R1, R2, V] = deal([]);
    [W, a, b, c, d, d1, d2, dA] = deal([]);
    [dB, dL, dP, dR, dV, dW, da, dh] = deal([]);
    [dr, ds, dx, dy, frac, h, k, omega] = deal([]);
    [q, r, s, sn, t, target, theta, u] = deal([]);
    [v, vol, vx, vy, w, x, y, z] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(isequal(s,[20 25]) && isequal(ds,[0 3]))
        case 2
            assert(max(abs(60*dA-pi*[9 36]))<1e-12 && dA(2)==4*dA(1))
        case 3
            assert(y==8 && abs(w+0.05)<1e-14 && abs(x*w+0.3)<1e-14)
        case 4
            assert(max(abs(x.^2+y.^2-100))<1e-12 && all(diff(dy)<0) && abs(dy(end)+200)<1e-3)
        case 5
            assert(dV==-45 && dP*V+P*dV==0 && P*V/(P+dP)>V+dV)
        case 6
            assert(abs(h-13.0540728933)<1e-9 && max(abs(frac-[0.5 5/16]))<1e-12 && dh(1)<dh(2) && abs(pi*(a^2-(a-h)^2)*dh(1)-1200)<1e-9)
        case 7
            assert(R==75 && max(abs(dR-[0.475 0.275]))<1e-12 && abs(diff(dR)+0.2)<1e-12)
        case 8
            assert(max(abs(dV-[50 70]))<1e-12 && max(abs(dP/P+k.*dV/V))<1e-12)
        case 9
            assert(max(abs(s-sqrt(19)*t))<1e-11 && max(abs(ds-sqrt(19)))<1e-12)
        case 10
            assert(abs(W-204.8)<1e-10 && dW==32 && abs(dB/B-1.75/16)<1e-12)
        case 11
            assert(abs(s-13)<1e-13 && abs(ds-pi/13)<1e-12)
        case 12
            assert(isequal([a b y],[130 150 90]) && abs(dy+2.5)<1e-12 && abs(da+y*dy/b)<1e-12)
        case 13
            assert(s==30 && ds==3 && abs(s*w-4)<1e-12 && abs(ds^2+(s*w)^2-25)<1e-12)
        case 14
            assert(max(abs(dx-pi*[48 75]))<1e-11 && dx(2)>dx(1))
        case 15
            assert(abs(dx-pi/2)<1e-12 && abs(-h*dx/(h^2+x^2)-w)<1e-12)
        case 16
            assert(abs(dh(1)-sqrt(28)*pi/90)<1e-12 && dh(2)==-dh(1))
        case 17
            assert(abs(y-3.5)<1e-12 && abs(ds-570/sqrt(24.25))<1e-10 && ds<120)
        case 18
            assert(abs(ds-sqrt(52-24*sqrt(2)))<1e-12 && abs(s^2-(52-24*sqrt(2))/9)<1e-12)
        case 19
            assert(abs(c-0.3)<1e-12 && max(abs(ds-[1 -1]*6*sqrt(0.91)))<1e-12 && all(abs(ds)<6))
        case 20
            assert(abs(s^2-109)<1e-12 && abs(w+11*pi/360)<1e-12 && abs(ds+0.668862312264665)<1e-12)
        case 21
            assert(max(abs(dr-0.03))<1e-12 && dV(2)==4*dV(1) && abs(0.03+0.001*sin(2.5*pi)-0.031)<1e-12)
    end
end
