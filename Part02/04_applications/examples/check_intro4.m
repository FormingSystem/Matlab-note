function [blocks,outputs,logText] = check_intro4()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = applications4_path(); %#ok<NASGU>
    notes = {
        '看第 2 笔数据对应的时刻。72 是占用量，2 是数组下标，1 才是这一笔的秒数。'
        '先数标记中的两个 1，再按下标 2、3 读回同一列的时刻和占用量。'
        '窗口中的第 1 笔来自原数组第 3 笔。直接用 1 读原时刻会错报成 0 秒。'
        '两次都从 0 秒取到 3 秒。第二轮增加了 1.5 秒这一笔，最大读数随之改变。'
        '前三笔的最后时刻为 0.8 秒。第 4 笔取自公式在 1 秒处的值，原数组保留不动。'
        '先查角度。60 度的余弦为 0.5。面积基准为 120，最后一行才是要比较的面积。'
        '最后一列只改显示。按保存的面积比较，第 3 档比第 1 档小约 0.004306 平方毫米。'
        '先舍入会让 60 度和 50 度并列。回到未舍入的数值，再加入 55 度，检查最小项的位置。'
        '两段记录的最高电压相同。第二轮不含 17 毫秒，但仍包含 58 毫秒。'
        '先看第 1 档与第 4 档的误差，再看末列。按已舍入的数选首项，档位会改变。'
        '先排除超过上限的频率。只在第 1 档与第 3 档中比较，选中分频数 17。'
        '目标为 3 MHz 时，候选中的第 3 项就是原表第 4 项。目标降到 2.5 MHz 时，四档输出全都过高。'
    };
    expected = {
        't_s q_KiB 0 64 1 72 2 72 3 64 peak=72 k=2 t=1 s'
        'hit: 0 1 1 0 k=2 t=1 s q=72 KiB k=3 t=2 s q=72 KiB'
        'pos: 3 4 j=1 k=3 q=72 KiB t(j)=0 s t(k)=2 s'
        'dt=1.0 n=4 k=2 t=1.0 s peak=72 KiB dt=0.5 n=7 k=4 t=1.5 s peak=73 KiB'
        't: 0.0 0.4 0.8 s sample 71.04 KiB model 72.00 KiB at 1 s gap 0.96 KiB'
        'sin=0.866025 cos=0.500000 base=120 scale=6 S=128.535898 mm^2'
        'deg S_mm2 shown 60 128.535898 128.5 40 129.017035 129.0 50 128.531593 128.5 70 128.875438 128.9 k=3 deg=50 S=128.531593 gap=0.004306 mm^2'
        'rounded first: 60 deg ties: 60 50 deg new: 55 deg 128.485416 mm^2 saved 0.046176 mm^2'
        'max=14 mV first=17 ms k=2 t=17 ms k=4 t=31 ms k=6 t=58 ms max=14 mV first=31 ms k=4 t=31 ms k=6 t=58 ms'
        'd MHz error 1dp 17 2.8235 0.0965 0.1 14 3.4286 0.5086 0.5 19 2.5263 0.3937 0.4 16 3.0000 0.0800 0.1 raw 16 rounded 17'
        'k=1 d=17 f=2.823529 MHz error=0.096471 MHz'
        'target=3 MHz j=3 k=4 d=16 f=3 MHz error=0 MHz target=2.5 MHz min 2.526316 MHz > limit'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'intro4.m'),notes,expected, ...
        '第二篇 第 4 章导入',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('INTRO4_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [R,S,U,a,b,best,cs,d,dt,e,f,h] = deal([]);
    [hit,idx,j,k,keep,peak,pos,q,qc,r,s,scale] = deal([]);
    [sn,t,target,tc,u,wall,windows] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(isequal(q,[64 72 72 64]) && peak==72 && k==2 && t(k)==1)
        case 2
            assert(isequal(idx,[2 3]) && isequal(t(idx),[1 2]) && all(q(idx)==72))
        case 3
            assert(isequal(pos,[3 4]) && j==1 && k==3 && peak==72 && t(k)==2 && t(j)==0)
        case 4
            assert(dt==0.5 && numel(t)==7 && k==4 && t(k)==1.5 && peak==73)
        case 5
            assert(numel(t)==3 && abs(max(q)-71.04)<1e-12 && peak==72 && k==4 && tc(k)==1)
        case 6
            assert(abs(cs-0.5)<1e-14 && abs(S-(132-2*sqrt(3)))<1e-12)
        case 7
            assert(k==3 && a(k)==50 && abs(best-128.531592711102)<1e-11 && S(1)>best)
            assert(isequal(round(S,1),[128.5 129 128.5 128.9]))
        case 8
            assert(j==1 && isequal(a(R==r),[60 50]) && k==5 && b(k)==55 && best<min(S))
        case 9
            assert(peak==14 && isequal(idx,[4 6]) && isequal(t(idx),[31 58]))
        case 10
            assert(k==4 && j==1 && abs(best-0.08)<1e-12 && f(k)==3 && r==0.1)
        case 11
            assert(isequal(pos,[1 3]) && k==1 && d(k)==17 && abs(best-(2.92-48/17))<1e-12)
        case 12
            assert(target==2.5 && isempty(pos) && min(f)>target)
            assert(j==3 && k==4 && best==0 && f(k)==3 && d(k)==16)
    end
end
