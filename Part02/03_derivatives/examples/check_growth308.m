function [blocks,outputs,logText] = check_growth308()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '每过两小时，中间列的数量和最后一列的瞬时增长率都翻倍。'
        '首列 t 是时间。第 2 列 a 恒为零，第 3 列 b 恒为 30，末列的负温差 c 逐渐增大。'
        '每小时的相对增长率约为 0.347。经过一整小时，增幅却超过 41%。'
        '第 11 小时的读数 414 只用于检验。负偏差代表模型高估，分母取 414。'
        '起点的相对率都是每小时 0.4。平台模型的相对率在下降，指数模型的保持不变。'
        '第二列和末列是同一种质量。第三列是瞬时变化率，单位为毫克每小时。'
        '第 12 小时恰好等于门限。每 3 小时读一次，下一笔才严格低于门限。'
        '每隔十分钟减半的是温差。最后一列是此刻每分钟的变化率。'
        '总时间从断电算起，余下时间从十分钟处算起。末行是直接按温度等比外推的错值。'
        '最后一行温度已舍入为 20，但温差仍小于零。末行检查温差是否等于零。'
        '前五行依次按年、半年、季度、月和日计息。最后一行给出同一时长的连续复利结果。'
        '先把微小数加到 1 上会丢掉增量，改用 log1p 计算。末行给出连续复利的年增幅。'
        '用检验读数作分母，相对偏差的绝对值超过 5%。换成预测值作分母会改变结论。'
        '约 48.30 分钟达到 17 度。每分钟采一次，首次达标在第 49 分钟。另两个目标不可达。'
    };
    expected = {
        'k = 0.346574 per h h count per_h 0 120.000 41.589 1 169.706 58.815 2 240.000 83.178 4 480.000 166.355'
        't a b c 0 0 30 -8 1 0 30 -4 2 0 30 -2'
        'k = 0.346574 per h gain = 41.4214 % for 40%: k = 0.336472 per h'
        'k = 0.101366 per h h obs model 3 200 200.00 7 300 300.00 11 414 450.00 error = -8.70 %'
        'h plateau rel exp 0 30.00 0.400 30.00 2 60.69 0.298 66.77 4 97.32 0.176 148.59'
        'h mg mg/h base2 0 80.000 -9.242 80.000 6 40.000 -4.621 40.000 9 28.284 -3.268 28.284 12 20.000 -2.310 20.000'
        'hit = 12.000 h back = 20.000 mg before = 20.000 mg first < at 15 h'
        'min gap C C/min 0 60.00 80.00 -4.159 10 30.00 50.00 -2.079 20 15.00 35.00 -1.040 30 7.50 27.50 -0.520'
        'total = 25.8496 min extra = 15.8496 min back = 30.000 C bad at 20 = 31.25 C'
        'min gap C eq 0 -12 8.000 0 10 -6 14.000 0 20 -3 17.000 0 600 -1.04e-17 20.000 1 gap zero = 0'
        'per_year periods amount 1 2 1123.6000 2 4 1125.5088 4 8 1126.4926 12 24 1127.1598 365 730 1127.4857 continuous 1127.4969'
        '1+x == 1: 1 ordinary = 1.00000000 stable = 1.06183655 limit = 1.06183655 annual = 6.18365 %'
        'k = 0.13515504 per h predicted = 180.000 error = -5.2632 % pass = 0 wrong = 1'
        'target first_min 17 49 20 Inf 21 Inf before = 16.96857 C at = 17.07183 C'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'growth308.m'),notes,expected, ...
        '第二篇第 3 章　3.8 指数级增长与衰减',nargout~=1,here);
    if nargout ~= 1
        verifyCases(blocks)
        fprintf('GROWTH308_OK sections=%d\n',numel(blocks))
    end
end

function verifyCases(blocks)
    [j,other,when,forecast,stable,delta,ordinary] = deal([]);
    column = strrep(blocks(1).code,'[0 1 2 4]','[0;1;2;4]');
    assert(~strcmp(column,blocks(1).code))
    assert(strcmp(evalc(column),evalc(blocks(1).code)))
    evalc(blocks(1).code);
    assert(max(abs(N-120*2.^(t/2)))<1e-10 && all(abs(dN./N-k)<eps))
    evalc(blocks(2).code);
    assert(all(a==0) && all(b==30) && isequal(c,[-8 -4 -2]))
    evalc(blocks(3).code);
    assert(abs(gain+1-sqrt(2))<1e-12 && abs(exp(other)-1.4)<1e-12)
    evalc(blocks(4).code);
    assert(isequal(p,[200 300 450]) && err==-36 && t(1)~=0)
    evalc(blocks(5).code);
    assert(p(1)==q(1) && p(1)*r(1)==12 && all(diff(r)<0) && all(q(2:end)>p(2:end)))
    evalc(blocks(6).code);
    assert(max(abs(m-b))<1e-12 && abs(m(3)-20*sqrt(2))<1e-12)
    evalc(blocks(7).code);
    assert(abs(hit-12)<1e-12 && t(j)==15 && m(j-1)==20 && m(j)<20)
    evalc(blocks(8).code);
    assert(max(abs(T-[80 50 35 27.5]))<1e-12 && all(k*d<0))
    evalc(blocks(9).code);
    assert(abs(t-extra-10)<1e-12 && abs(t-10*log2(6))<1e-12 && bad==31.25)
    evalc(blocks(10).code);
    assert(all(d<0) && T(end)==20 && 20-T(3)==3)
    evalc(blocks(11).code);
    assert(all(diff(A)>0) && A(end)<1000*exp(0.12) && abs(A(1)-1123.6)<1e-10)
    evalc(blocks(12).code);
    assert(ordinary==1 && abs(stable-exp(r))<1e-12 && stable>1)
    evalc(blocks(13).code);
    assert(forecast==180 && rel< -0.05 && abs(delta)<=0.05*forecast)
    evalc(blocks(14).code);
    assert(isequal(when,[49 Inf Inf]) && u(1)<17 && u(2)>=17)
    nearStart = strrep(blocks(14).code,'[17 20 21]','[4+eps(4) 12 16 20]');
    evalc(nearStart);
    assert(x(1)==0 && isequal(when,[1 20 40 Inf]))
    assert(all(u(1,:)<goal(ok) & u(2,:)>=goal(ok)))
    endpoints = strrep(blocks(14).code,'[17 20 21]','[3 4 20 21]');
    evalc(endpoints);
    assert(isequal(when,[0 0 Inf Inf]) && isempty(u))
    assert(20-16*2^(-1200/20)==20 && 16*2^(-1200/20)>0)
end
