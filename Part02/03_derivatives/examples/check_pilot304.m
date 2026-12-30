function [blocks,outputs,logText] = check_pilot304()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '四行依次指定终点高度、终点斜率、起点高度和起点斜率。末行是最大绝对残差。'
        'x 是剩余距离，按飞行次序递减。y 是高度，m 是高度对剩余距离的斜率。'
        '第一列用分钟。w 用千米每小时，a 用千米每平方小时。向上为正，两端按段内单侧读。'
        'n 是等分份数。inner 只看内部点，peak 包含两端。加密以后，第一处内点更靠近起点。'
        '假设上限为每平方小时 1385 千米。将下界写成 104.78 千米再回代，仍略微超限。'
        '先求恰好满足上限所需的秒数，再乘水平速率。最后一行换回千米，核对上一例。'
        '这次换回 6 千米的例子。50 千米过短，51 千米通过，原先的 60 千米也满足要求。'
        '每行是一对横纵坐标。第 2 行已过四分之一时间，剩余四分之三的水平距离。'
        '两次都经过中点。路径斜率不为零，水平加速度从 0 变为 240，竖直加速度也随之改变。'
        '距离后是两组峰值。末四列依次为 A 通过、B 通过、共同通过、共同首档。60 千米处 B 恰好取等。'
        '五个高度只给出三个内部时刻的估计。只看这三行会通过，核对两端才发现超限。'
    };
    expected = {
        'rank = 4 p = [-2 3 0 0] residual = 2.22045e-16'
        'x r y m 60 1.00 6.0000 0.0000 45 0.75 5.0625 0.1125 30 0.50 3.0000 0.1500 15 0.25 0.9375 0.1125 0 0.00 0.0000 0.0000'
        'min x w a 0.0 60 -0.00 -1296 2.5 45 -40.50 -648 5.0 30 -54.00 0 7.5 15 -40.50 648 10.0 0 -0.00 1296'
        'n min inner peak 4 2.500 648.0 1296.0 8 1.250 972.0 1296.0 16 0.625 1134.0 1296.0'
        'limit = 104.782394421 km km peak ok 104.00 1405.917 0 104.78 1385.063 0 105.00 1379.265 1'
        'K = 0.10686728 m/s^2 T = 785.867958 s D = 104.782394 km'
        'limit = 50.911688 km km peak ok 50 1866.240 0 51 1793.772 1 60 1296.000 1'
        'min x y 0.000 104.782 11.0000 3.274 78.587 9.2812 6.549 52.391 5.5000 9.823 26.196 1.7188 13.098 0.000 0.0000'
        'slope = 0.15 ddx = 0 a = 0 ddx = 240 a = 36'
        '50: 1244 1728 0 0 0 0 55: 1028 1428 1 0 0 0 60: 864 1200 1 1 1 1 65: 736 1022 1 1 1 0 70: 635 882 1 1 1 0 75: 553 768 1 1 1 0 80: 486 675 1 1 1 0'
        'min 2 a -1012.5 min 4 a 0.0 min 6 a 1012.5 inner 1 full 0 peak = 2025.0'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'pilot304.m'),notes,expected, ...
        '第二篇第 3 章　飞行员应该从哪里开始下降',nargout~=1,here);
    if nargout ~= 1
        verifyModel(blocks)
        fprintf('PILOT304_OK sections=%d\n',numel(blocks))
    end
end

function verifyModel(blocks)
    % 改用经过时间的多项式，独立验证剩余距离坐标中的位置、速度、加速度。
    for row = [6 60 360;11 105 480;6 48 360].'
        h = row(1); L = row(2); v = row(3);
        T = L/v;
        t = linspace(0,T,201);
        r = (L-v*t)/L;
        c = [2*h/T^3 -3*h/T^2 0 h];
        d = polyder(c);
        a = polyval(polyder(d),t);
        assert(max(abs(polyval(c,t)-h*r.^2.*(3-2*r)))<1e-12)
        assert(max(abs(polyval(d,t)+6*h*v/L*r.*(1-r)))<1e-10)
        assert(max(abs(a-6*h*v^2/L^2*(1-2*r)))<1e-9)
        assert(all(diff(polyval(c,t))<0))
        assert(abs(min(polyval(d,t))+1.5*h/T)<1e-10 && abs(a(101))<1e-9)
        assert(abs(a(1)+a(end))<1e-9 && a(1)<0)
    end
    k = 1385;
    L = 480*sqrt(66/k);
    assert(abs(480/3.6*sqrt(6*11000/(k/12960))/1000-L)<1e-11)
    assert(66*480^2/round(L,2)^2>k && 66*480^2/ceil(L)^2<k)
    % T1 用两条相同初速度的局部路径独立复算。
    dt = 1e-4;
    for acc = [0 240]
        t = [-dt 0 dt];
        r = (30-360*t+0.5*acc*t.^2)/60;
        y = 6*r.^2.*(3-2*r);
        assert(abs(diff(y,2)/dt^2-0.15*acc)<1e-4)
    end
    % T2 相等应接收；减小上限时首档改变，继续减小会没有共同解。
    testChoices(blocks(10).code)
    % T3 等距二阶差分只覆盖三个内部值。
    y = [6 5.0625 3 0.9375 0];
    assert(isequal(diff(y,2)*30^2,[-1012.5 0 1012.5]))
    assert(6*6*360^2/48^2==2025)
    % 去掉端点切线等假设后，另一条五次曲线能通过同样的记录。
    z = -1:0.5:1;
    p = [-0.1 0 1.625 0 -4.525 3];
    assert(max(abs(polyval(p,z)-y))<1e-12)
    b = polyder(polyder(p))*15^2;
    assert(max(abs(polyval(b,[-1 1])-[-1743.75 1743.75]))<1e-10)
    assert(all(abs(roots(polyder(b)))>1))
end

function testChoices(source)
    a = []; j = []; ok = []; use = []; first = [];
    evalc(source);
    assert(isequal(size(a),[2 7]) && isequal(size(use),[1 7]))
    assert(isequal(ok(:,2),[true;false]) && a(2,3)==1200 && j==3 && isequal(find(first),3))
    evalc(strrep(source,'k = 1200;','k = 1199;'));
    assert(j==4 && isequal(find(first),4))
    evalc(strrep(source,'k = 1200;','k = 600;'));
    assert(isempty(j) && ~any(use) && ~any(first))
end
