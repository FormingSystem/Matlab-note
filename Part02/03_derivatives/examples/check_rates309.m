function [blocks,outputs,logText] = check_rates309()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '第一行是由直径换算出的半径。后两行分别是体积对半径的导数和半径对时间的导数。'
        '首列是直径。第二列按半径计算，第三列误把直径当作半径，第三列是第二列的四分之一。'
        '每行的前两列给出半径变化的时间跨度及平均速率。末列为平均速率减去瞬时速率。'
        '第一行是梯顶高度。第二行以向上为正，第三行只看下滑的快慢。'
        '中间一行高度为零，最后一行位置无效。两行的末列都没有计算值，原因却不同。'
        '每行给出同帧结果和误用另一帧速度的结果。最后一列把错误速度代回本帧的约束。'
        '水面半径是水深的一半。末行故意把水面半径当作常数，得到的上升速度是正确值的三倍。'
        '同一高度先比较注入和排出，再比较同一净流量在不同深度造成的液位变化率。'
        '前两行给出距离和带符号的距离变化率。末行是相对速度的大小，通常与接近速率不同。'
        '第一列在零点两侧各取两个时刻。第二列左右异号，第三列随时刻靠近零而趋于零。'
        '第一行是当前角，单位为度。第二行是角速度，单位为弧度每秒。末行按每分钟转数表示。'
        '两次跟踪角速度相同，目标离垂足越远，反算的直线速度越大。末列用原式验回角速度。'
        '首列是帧号。第二列检查几何条件，第三列检查本帧能否用除法求解。末列保留原次序。'
        '时间列以秒计。两个根分别代回高度公式，末列的正负号给出经过时的方向。'
    };
    expected = {
        'r = 10.0 cm dV/dr = 1256.6371 cm^2 dr/dt = 0.2000 cm/s'
        'D_cm dr_cm/s bad_cm/s 20 0.2000 0.0500 40 0.0500 0.0125'
        'dt_s avg_cm/s err_cm/s 1.00 0.196128 -3.872e-03 0.10 0.199601 -3.987e-04 0.01 0.199960 -3.999e-05'
        'y = 8.00 m dy/dt = -0.30 m/s speed = 0.30 m/s'
        'x_m valid y_m dy_m/s 6 1 8.0 -0.30 10 1 0.0 NaN 11 0 NaN NaN'
        'id dy_m/s bad_m/s err_m2/s 1 -0.300 +0.225 +4.200 2 +0.400 -0.533 -5.600'
        'r = 1.00 m dh/dt = 0.100 m/min fixed r = 0.300 m/min'
        'h_m net_m3/min dh_m/min 2 +0.31416 +0.1000 2 -0.31416 -0.1000 4 +0.31416 +0.0250'
        's = 5.00 m ds/dt = -2.80 m/s relative = 2.8284 m/s'
        't_s d1_m/s d2_m/s -1.0 -1.00 -1.00 -0.1 -1.00 -0.10 0.1 +1.00 +0.10 1.0 +1.00 +1.00'
        'angle = 36.870 deg rate = 0.2400 rad/s rpm = 2.29183'
        'x_m dx_m/s rate_rad/s 3 1.500 0.2400 6 3.120 0.2400'
        'id valid ok dx_m/s 1 1 1 -1.00 2 1 0 NaN 3 0 0 NaN 4 1 1 +1.00'
        't_s h_cm dh_cm/s 5.90419 6.5000 +0.094252 15.63427 6.5000 -0.049807'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'rates309.m'),notes,expected, ...
        '第二篇 3.9　相关变化率',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('RATES309_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    % evalc 写入的变量须先声明，避免 MATLAB 把 area 等名字解析为函数。
    [D, H, L, R, V, V0, a, area] = deal([]);
    [avg, back, bad, d1, d2, dV, dh, dr] = deal([]);
    [ds, dt, dx, dy, err, f, h, net] = deal([]);
    [ok, q, qin, qout, r, r0, r1, s] = deal([]);
    [s1, s2, t, theta, turns, valid, w, x] = deal([]);
    [y, z] = deal([]);
    evalc(code);
    switch index
        case 1
            % 仪表的整厘米读数在除法前转换，避免先舍入再转浮点。
            rawD = uint8(21);
            assert(isequal(rawD/2,uint8(11)) && double(rawD)/2==10.5)
            assert(r==10 && abs(dr-0.2)<1e-14 && abs(area-400*pi)<1e-11)
        case 2
            assert(max(abs(dr-[.2 .05]))<1e-14 && all(bad==dr/4))
        case 3
            assert(all(avg<.2) && all(diff(avg)>0) && abs(avg(end)-.2)<5e-5)
        case 4
            assert(y==8 && abs(dy+.3)<1e-14 && abs(x*dx+y*dy)<1e-12)
        case 5
            assert(isequal(ok,[true false false]) && y(2)==0 && isnan(y(3)) && all(isnan(dy(2:3))))
        case 6
            assert(max(abs(dy-[-.3 .4]))<1e-12 && all(abs(err)>4))
        case 7
            assert(abs(dh-.1)<1e-12 && abs(bad-.3)<1e-12 && r==1)
        case 8
            assert(max(abs(dh-[.1 -.1 .025]))<1e-12 && all(abs(pi*(h/2).^2.*dh-net)<1e-12))
        case 9
            assert(s==5 && abs(ds+2.8)<1e-12 && abs(ds)<hypot(dx,dy))
        case 10
            assert(isequal(d1,[-1 -1 1 1]) && max(abs(d2-t))<1e-14)
        case 11
            other = atan(-x/a);
            assert(other<0 && abs(other+theta)<eps)
            assert(abs(w-.24)<1e-14 && abs(cos(theta)-.8)<1e-14 && abs(turns*2*pi/60-w)<eps)
        case 12
            assert(max(abs(dx-[1.5 3.12]))<1e-13 && all(abs(back-.24)<1e-13))
        case 13
            assert(isequal(valid,[true true false true]) && isequal(ok,[true false false true]) && isequaln(dx,[-1 NaN NaN 1]))
        case 14
            assert(max(abs(h(t)-6.5))<1e-12 && t(1)<10 && t(2)>10 && dh(1)>0 && dh(2)<0 && max(abs(dh-(4-.4*t)./r(t).^3))<1e-12)
    end
end
