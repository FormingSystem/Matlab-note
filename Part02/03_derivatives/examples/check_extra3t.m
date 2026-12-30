function [blocks,outputs,logText] = check_extra3t()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '前三行观察 3 秒，后三行只观察 1 秒。时刻以秒计，变化率以 KiB/s 计。缩短时段后要重新检查空集。'
        '两档规则各查两次。先查是否采到，再读漏报列。原题的 73 档漏报，改为严格大于时变成 72 档。'
        '先对照 98 和 99 的末列，再看 100 的高度。只在失效的位置填 NaN，保留能确定的量。'
    };
    expected = {
        '3s B=72 t=1.0 v=+4 t=2.0 v=-4 3s B=73 t=1.5 v=+0 3s B=74 none 1s B=72 t=1.0 v=+4 1s B=73 none 1s B=74 none'
        'q: 64 72 72 64 B ge gt miss_ge miss_gt 72 1 0 0 1 73 0 0 1 0 74 0 0 0 0'
        'x y v dy s 60 80.00 -1.50 -1.50 -1.54 98 19.90 -9.85 -9.85 -19.90 99 14.11 -14.04 -14.04 NaN 100 0.00 NaN NaN NaN 101 NaN NaN NaN NaN'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'extra3t.m'),notes,expected, ...
        '第二篇 第 3 章附加题',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('EXTRA3T_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [B,dy,gt,i0,i1,iv,lost,miss,q,seen,t,v] = deal([]);
    [x,y] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(B==74 && last==1 && isempty(t))
        case 2
            assert(isequal(q,[64 72 72 64]) && isequal(find(miss),2) && isequal(find(lost),1))
        case 3
            assert(nnz(i0)==4 && nnz(iv)==3 && nnz(i1)==2 && y(4)==0 && isnan(y(5)) && v(1)==-1.5 && s(2)==-sqrt(396))
    end
end
