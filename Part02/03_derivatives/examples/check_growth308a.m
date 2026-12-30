function [blocks,outputs,logText] = check_growth308a()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '逐小时增加 8% 和连续相对增长率为每小时 0.08，给出的整期增幅不同。'
        '30 分钟先换成半小时。倒数第二行给到达时刻，末行回查那一刻的数量。'
        '3 小时跨过两个相等的时段。两段的倍数都等于 150 除以 60。'
        '初值对应 0 小时。算达标时刻时，要把从第 1 小时算起的时长加回 1。'
        '第 2、3 行用同一笔 204 核验。两段估得的系数相同，但起点不在同一条曲线上。'
        '末行只有预测值，无法核对误差。'
        '降至原来的 85% 和损失 85% 是两种目标。两次回代分别得到 81.6 和 14.4 毫克每升。'
        '第 48 天末略高于 10 mg，第 49 天末已低于 10 mg。'
        '末行只算满三次减半。多出的 5 年仍在衰减。'
        '用 8 分钟保留 0.72 的条件求系数。两行把算出的时间代回，分别核对剩余比例 1/2 和 1/3。'
        '剩余 68%，损失 32%。末行展示把两者对调的后果。'
        '存储的比例是 0，对数仍可按经过的半衰期数直接算出。检测标记为 0 表示未检出。'
        '800 万年恰好经历四次减半。检测标记为 1，最后一行回代极限年数。'
    };
    expected = {
        'model = 813.599 other = 806.216 one hour = 8.3287 %'
        'k = 1.386294 /h N = 1200.00 rate = 1663.553 /h time = 2.111196 h check = 1400.000'
        'k = 0.610860 /h N = 375.000 rate = 229.073 /h time = 4.605652 h check = 1000.000'
        '100k = 34.65736 start = 141.421 N = 475.683 rate = 164.859 /h time = 6.813781 h check = 1500.000'
        'pred data err(%) 172.80 180 4.000 207.36 204 -1.647 216.00 204 -5.882 231.20 220 -5.091'
        'pred data err(%) 86.40 90 4.000 135.00 108 -25.000 118.31 114 -3.779 next = 129.60'
        'time = 8.12595 s C = 81.600 mg/L C/C0 = 0.850 other = 94.85600 s back = 14.400 mg/L'
        'm(27) = 22.6274 mg time = 48.20529 d check = 10.0000 mg bracket = 10.08 9.70 mg'
        'm(65) = 12.6134 mg time = 74.73931 yr check = 9.0000 mg floor = 15.0000 mg'
        'k = -0.041063 /min ratio min back 0.50000 16.8801 0.50000 0.33333 26.7543 0.33333'
        'age = 2781.967 yr check = 0.6800 other = 8219.281 yr'
        'halves = 1600 stored = 0 log10 = -481.647993 detect = 0 latest = 44828.921 yr'
        'ratio = 0.06250 detect = 1 latest = 17931568.569 yr check = 0.00200'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'growth308a.m'),notes,expected, ...
        '第二篇 3.8　指数级增长与衰减　练习 Z01～Z13',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('GROWTH308A_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    evalc(code);
    switch index
        case 1
            assert(exact>other && abs(log(exact/N0)/3-0.08)<eps)
        case 2
            assert(abs(N(2)-75*2^4)<1e-9 && abs(N(hit)-1400)<1e-9)
            assert(abs(2*hit-log2(1400/75))<1e-12)
        case 3
            assert(abs(N(3)-60*(150/60)^2)<1e-9 && abs(N(hit)-1000)<1e-9)
            h = 1e-5;
            assert(abs((N(3+h)-N(3-h))/(2*h)-k*N(3))<1e-6)
        case 4
            assert(max(abs(N([1 5 hit])-[200 800 1500]))<1e-9)
            assert(abs(N(0)-100*sqrt(2))<1e-10 && N(hit-1)<1500)
        case 5
            assert(ka==kb && a(20)~=b(20) && kc<kb)
            ref = [100*1.2^3 100*1.2^4 150*1.2^2 204^2/180];
            assert(max(abs(p-ref))<1e-10 && norm(y.*(1-err/100)-p)<1e-10)
        case 6
            assert(norm(pred-[50*1.2^3 60*1.5^2 90*1.2^1.5 90*1.2^2])<1e-9)
            assert(numel(err)==3 && norm(data.*(1-err/100)-pred(1:3))<1e-10)
        case 7
            assert(abs(C(t)-81.6)<1e-10 && abs(C(log(0.15)/k)-14.4)<1e-10)
        case 8
            assert(m(48)>10 && m(49)<10 && abs(m(hit)-10)<1e-10)
            assert(abs(m(27)-16*sqrt(2))<1e-10)
        case 9
            assert(abs(m(65)-15*2^(-1/4))<1e-10 && abs(m(t)-9)<1e-10)
        case 10
            assert(k<0 && t(2)>t(1) && norm(back-r)<1e-12)
        case 11
            assert(0<age && age<H && abs(2^(-age/H)-0.68)<eps)
        case 12
            assert(r==0 && isfinite(lg) && lg<log10(realmin*eps))
            assert(t>last && abs(2^(-last/H)-limit)<1e-14)
        case 13
            assert(r==1/16 && r>limit && t<last)
            assert(2^(-(last-1)/H)>limit && 2^(-(last+1)/H)<limit)
    end
end
