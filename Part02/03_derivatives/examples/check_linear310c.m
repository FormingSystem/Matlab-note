function [blocks,outputs,logText] = check_linear310c()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '首行是体积误差估计（mm³），次行是表面积误差估计（mm²）。末行按棱长上限重算体积增量。'
        '首列是周长微分，次列是周长实际增量，两者都以毫米计。末列是带符号的百分变化。'
        '两行分别对应表面积和体积。首列单位依次为 mm²、mm³，末列是百分误差估计。'
        '先把直径与厚度统一为毫米。后两行依次是镀层体积的微分估计和两半球体积之差。'
        '首列以毫米计，其余三列以立方毫米计。壁厚加倍时，末列漏算的体积变为原来的四倍。'
        '首列为角度偏差。第二列为长度微分，第三列为实际增量。末列是长度微分占原长的百分比。'
        '首列为电阻的百分变化。后两列是电流的百分变化，分别用微分和恒压公式计算。'
        '三列分别是管径的百分变化、流量的百分变化估计和按四次方模型重算的百分变化。'
        '前四行依次是常数、常数倍、和、积的微分。最后两行是商和幂的微分。'
        '第二、三行是同一正边界的弧度数和度数。末两行在边界两侧试算，只有前者低于百分之一。'
        '第二列为相对基点的横坐标增量，最后一列为函数值的线性近似。两行使用相同的基点斜率。'
        '首行是基点处的斜率。表中第二列是目标点的斜率，末列只用基点斜率估计函数值。'
    };
    expected = {
        'abs rel pct 12.960 0.00750 0.75 4.320 0.00500 0.50 V_plus - V = 12.992427 mm^3'
        'dC_mm true_mm pct -0.56549 -0.56549 -0.50 0.56549 0.56549 0.50'
        'abs rel pct 7.200 0.00255 0.2546 54.000 0.00382 0.3820'
        'r = 80.0 mm linear = 1.005310 mL shell = 1.005624 mL'
        't_mm dV_mm3 wall_mm3 gap 0.10 125.664 126.920 1.257 0.20 251.327 256.354 5.027'
        'deg dL_cm true_cm pct -0.5 2.1161 2.1540 1.511 0.5 -2.1161 -2.0794 -1.511'
        'R_pct dI_pct true_pct -2.0 2.00 2.04082 2.0 -2.00 -1.96078'
        'D_pct dQ_pct true_pct -3.0 -12.00 -11.47072 3.0 12.00 12.55088'
        'case value 1 0.000000 2 -1.200000 3 -0.500000 4 -1.600000 5 -0.088889 6 -3.200000'
        'at 12 deg = 0.734841 % limit = 0.24409670 rad limit = 13.985710 deg deg err_pct 13.98 0.999178 13.99 1.000618'
        'x dx approx 1.8 -0.20 6.40 2.2 0.20 7.60'
        'slope at a = 4.00 x slope approx 2.95 3.96264 -7.20 3.05 4.03764 -6.80'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'linear310c.m'),notes,expected, ...
        '第二篇 3.10　线性近似与微分　练习 U41～U52',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('LINEAR310C_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    % 对照未舍入值。另从体积差、角度端点和输入换算复核。
    [a,actual,b,c,C,d,da,dc,dC,dD,dI,dL,dR,dS,dV] = deal([]);
    [D,du,dv,dx,err,fa,gap,ga,gp,h,I,L,linear,q,r,rel] = deal([]);
    [R,rs,rv,shell,slope,t,u,v,V,wall,x] = deal([]);
    evalc(code);
    switch index
        case 1
            near([dV dS rv rs],[12.96 4.32 0.0075 0.005])
            assert((a+da)^3-a^3>dV && a^3-(a-da)^3<dV)
        case 2
            near(dC,C*[-0.005 0.005])
            near(dC,actual)
        case 3
            near([dS dV],[7.2 54])
            near([rs rv],[2 3]*dc/c)
        case 4
            near([r t],[80 0.025])
            near(shell-dV,2*pi*t^2*(r+t/3))
        case 5
            near(gap,pi*h*t.^2)
            near(gap(2)/gap(1),4)
            near(dV,pi*[40 80])
        case 6
            near(dL/L,[1 -1]*sqrt(3)*pi/360)
            near(actual,70./sind([29.5 30.5])-140)
            assert(actual(1)>dL(1) && actual(2)>dL(2))
        case 7
            near(dI/I,-dR/R)
            near(rel,-dR./(R+dR))
            assert(rel(1)>0.02 && abs(rel(2))<0.02)
        case 8
            near(linear,[-0.12 0.12])
            near(actual-linear,u.^2.*(6+4*u+u.^2))
        case 9
            near(d,[0 -1.2 -0.5 -1.6 -4/45 -3.2])
            near(q*v+u/v*dv,du)
        case 10
            near(a,pi/15)
            near(b,1.01*sin(b))
            assert(b>deg2rad(13.98) && b<deg2rad(13.99))
            assert(isnan(err(0)) && err(-a)==err(a))
        case 11
            near(L,[6.4 7.6])
            near(L-(7+3*dx-dx.^2/2),[0.02 0.02])
        case 12
            near(L,[-7.2 -6.8])
            assert(gp(x(1))<4 && gp(x(2))>4)
    end
end

function near(actual,reference)
    assert(isequal(size(actual),size(reference)) && all(abs(actual-reference)<1e-9,'all'))
end
