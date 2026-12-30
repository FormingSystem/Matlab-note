function [blocks,outputs,logText] = check_growth308b()
% 一项输出用于清单选段，其他调用逐节和整份复算。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '横坐标为 2 时读到 12。用左右两点检验斜率，再除以曲线在该点的高度。'
        '温差在 16 分钟内保留六成。倒数第二行用到达时间复算温度，末行查相邻整分钟。'
        '负数表示比第一次记录早。第一列从 13:40 起算，第二列为摄氏温度。'
        '物体低于室温，温差和系数都为负。末列的升温速度为正且逐渐减小。'
        '58 摄氏度时的降温速率给出负斜率。末行用两侧的温度做差，独立核对。'
        '首列为千米，第二列为千帕。最后一列改用米和每米的系数复算压强。'
        '左列为每年的结息次数，末行为连续复利。右列为两年末的本息，单位为元。'
        '前五行依次为每年、每半年、每月、每周、每日结息。末行的连续复利金额最高。'
        '第二行检验翻倍。最后一行改把 3.6% 当作有效年利率，翻倍所需时间更长。'
    };
    expected = {
        'x y dy/dx 0 26.70649 -10.68260 2 12.00000 -4.80000 5 3.61433 -1.44573 ratio = -0.400000'
        'k = -0.0319266 /min T(16) = 60.000 C T(40) = 40.731 C hit = 37.711 min check = 42.000 C 37,38 min = 42.413 41.834 C'
        'offset = -20.00 min off = 13:20 min C -20 71.0 0 47.0 20 35.0'
        'k = -0.042569 /min min C C/min 0.000 6.0 0.8514 12.000 14.0 0.5108 24.000 18.8 0.3065 28.283 20.0 0.2554'
        'k = -0.033333 /min t = 15.3248 min T = 58.000 C slope = -1.200000 C/min'
        'km kPa check 0.00 100.000 100.000 1.60 82.000 82.000 4.80 55.137 55.137 6.35 45.493 45.493'
        '1 3294.91200 4 3300.39070 12 3301.64490 52 3302.13097 365 3302.25635 8760 3302.27632 inf 3302.27719'
        'n amount 1 7036.8744 2 7040.8335 12 7044.1826 52 7044.7020 365 7044.8358 inf 7044.8580'
        't = 19.25409 years factor = 2.00000 annual = 3.66558% annual log = 0.03600 if annual = 19.59862 years'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'growth308b.m'),notes,expected, ...
        '第二篇 3.8　指数级增长与衰减　练习 Z14～Z22',nargout~=1,here);
    if nargout ~= 1
        verifyCases(blocks)
        fprintf('GROWTH308B_OK sections=%d\n',numel(blocks))
    end
end

function verifyCases(blocks)
    evalc(blocks(1).code);
    assert(v(2)==12 && max(abs(d+0.4*v))<1e-7 && v(1)>v(2))
    evalc(blocks(2).code);
    assert(abs(T(hit)-42)<1e-10 && T(37)>42 && T(38)<42)
    evalc(blocks(3).code);
    assert(isequal([hh mm],[13 20]) && max(abs(T-[71 47 35]))<1e-10)
    evalc(blocks(4).code);
    assert(all(k*(T-26)>0) && all(diff(T)>0) && abs(T(end)-20)<1e-10)
    evalc(blocks(5).code);
    assert(abs(s+1.2)<1e-7 && abs(T(t)-58)<1e-10 && t>15 && t<16)
    evalc(blocks(6).code);
    assert(max(abs(P-Q))<1e-10 && abs(P(3)-100*0.82^3)<1e-10)
    assert(abs(P(end)-100*exp(k*6350))>40)
    evalc(blocks(7).code);
    assert(all(diff([A limit])>0) && max(abs(A-3000*exp(2*n.*log1p(r./n))))<1e-8)
    assert(round(A(end),2)==round(limit,2) && round(A(end),3)~=round(limit,3))
    evalc(blocks(8).code);
    assert(all(diff([A limit])>0) && max(abs(A-6400*(1+r./n).^(4*n)))<1e-8)
    evalc(blocks(9).code);
    assert(eff>r && 19<t && t<20 && abs((1+eff)^t-2)<1e-10 && (1+r)^t<2)
end
