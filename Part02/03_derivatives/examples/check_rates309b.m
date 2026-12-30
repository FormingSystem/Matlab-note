function [blocks,outputs,logText] = check_rates309b()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '两行车距不同，最后一列都为每分钟 30 米。'
        '第一行是到光源的距离，最后一行的负号表示影高在减小。'
        '第一行计入先走的 40 秒，第二行显示把时钟对齐方式弄错的后果。'
        'C 和 D 的距离变化率大小相同、符号相反，B 只测到水平间距。'
        '第二行仅计高的贡献，末行的负号说明底边在缩短。'
        '斜绳长 5 米，水平距离的导数与两侧位置差商都约为负 1 米每秒。'
        '两个运动时长分别为 4 秒和 2 秒，末行是两球速度之差。'
        '第一行与第二行分别是竖直间距与斜距，后者的增长率是每秒 11.76 米。'
        '每行流量均为立方米每分钟，最后一行等于前两行之和。'
        '三行依次给出纵向速度、距离变化率和运动速率，后两行大小不同。'
        '第二行是长乘当前水面宽度所得的水平面积，末行已换成厘米每分钟。'
        '前两列的水深和宽度用厘米，第三列的上升速度用厘米每分钟。'
        '第一行使用半径与高度之比，第二行故意把直径当作半径。'
        '先按第一种水深读水面长度和面积，再按末两行的水深比较浅底淹没前后的上升速度。'
        '前两行分别是改变底和改变高的贡献，第三行是总面积变化率。'
        '首行是水平距离，后两行分别用弧度每秒和度每秒表示仰角变化率。'
    };
    expected = {
        'min s_m m/min 2.5 75.0 30.00 4.0 120.0 30.00'
        'x = 9.0 m y = 3.0 m dy/dt = -0.400 m/s'
        'lag_s gap_m m/s 40 410 3.20475 0 350 3.11251'
        'C = -2.68328 m/s D = +2.68328 m/s B = -6.00000 m/s'
        'b = 12.00 cm byH = 5.40 cm^2/min db/dt = -1.20 cm/min'
        'rope = 5.00 m dx/dt = -1.000000 m/s check = -1.000000 m/s'
        'fall = 78.4 19.6 m gap = 58.8 m rate = 19.6 m/s'
        'vertical = 58.8 m distance = 98.0 m rate = 11.76 m/s'
        'net = 0.376991 m^3/min out = 0.030000 m^3/min in = 0.406991 m^3/min'
        'dy/dt = 3.141593 mm/s ds/dt = 4.220699 mm/s speed = 4.343916 mm/s'
        'width = 0.70 m area = 5.60 m^2 rise = 5.00 cm/min'
        'h_cm w_cm cm/min 40 60 5.00 20 30 10.00'
        'r_m m/min 3.0 0.159155 6.0 0.039789'
        'length = 8.0 m area = 32.0 m^2 h=1 m: 0.025000 m/min h=2.5 m: 0.015385 m/min'
        'base = 2.598076 mm^2/s high = 2.598076 mm^2/s rate = 5.196152 mm^2/s'
        'x = 48.0 m omega = -0.025000 rad/s omega = -1.432394 deg/s'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'rates309b.m'),notes,expected, ...
        '第二篇 3.9　相关变化率　练习 R17～R32',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('RATES309B_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    % evalc 写入的变量须先声明，避免 MATLAB 把 area 等名字解析为函数。
    [A, a, b, byH, d, dA, da, db] = deal([]);
    [dh, dhFull, ds, dt, du, dx, dy, fromA] = deal([]);
    [fromH, h, hFull, inQ, k, lag, leftX, len] = deal([]);
    [netQ, omega, outQ, pos, r, rightX, s, t] = deal([]);
    [testV, u, v, w, x, y] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(isequal(s,[75 120]) && all(ds==30))
        case 2
            assert(x==9 && y==3 && abs(dy+0.4)<1e-12)
        case 3
            assert(isequal(y,[410 350]) && ds(1)>ds(2))
            assert(abs(ds(1)-3.204754105669495)<1e-12)
        case 4
            assert(abs(ds(1)+6/sqrt(5))<1e-12)
            assert(ds(1)==-ds(2) && du(1)==-6)
        case 5
            assert(b==12 && abs(db+1.2)<1e-12)
            assert(abs((db*h+b*dh)/2-dA)<1e-12)
        case 6
            assert(s==5 && abs(dx+1)<1e-12 && abs(testV+1)<1e-7)
        case 7
            assert(isequal(u,[4 2]) && abs(s-58.8)<1e-12 && abs(ds-19.6)<1e-12)
        case 8
            assert(abs(s-98)<1e-12 && abs(ds-11.76)<1e-12 && ds<dy)
        case 9
            assert(abs(inQ-(0.12*pi+0.03))<1e-12 && inQ>netQ)
        case 10
            assert(abs(y-sqrt(3))<1e-12 && abs(dy-pi)<1e-12)
            assert(abs(ds-(3+sqrt(3)*pi)/2)<1e-12 && v>ds)
        case 11
            assert(abs(w-0.7)<1e-12 && abs(dh-0.05)<1e-12)
            assert(abs(dh*8*(0.4+h)-0.28)<1e-12)
        case 12
            assert(max(abs(dh-[0.05 0.10]))<1e-12 && dh(2)==2*dh(1))
        case 13
            assert(isequal(r,[3 6]) && abs(dh(1)-1/(2*pi))<1e-12)
            assert(dh(1)==4*dh(2))
        case 14
            assert(leftX==1 && rightX==3 && len==8)
            assert(abs(dh-0.025)<1e-12 && abs(dhFull-1/65)<1e-12)
            trial = strrep(code,'h = 1;','h = 0.5;');
            shown = evalc(trial);
            assert(w*len==24 && contains(shown,'h=0.5 m: 0.033333 m/min'))
            assert(abs(dh-1/30)<eps && abs(dhFull-1/65)<eps)
        case 15
            assert(abs(dA-3*sqrt(3))<1e-12 && abs(dA-fromA-fromH)<1e-12)
        case 16
            assert(x==48 && abs(omega+0.025)<1e-12)
            assert(abs(rad2deg(omega)+4.5/pi)<1e-12)
    end
end
