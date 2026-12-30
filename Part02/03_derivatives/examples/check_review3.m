function [blocks,outputs,logText] = check_review3()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '两端的内层值相等，内层斜率却一负一正。比较最后两列的符号。'
        '漏掉内层的导数时，第三行仍与差商相合。右列只检查完整的式子。'
        '积与商在同一个横坐标取数。复合的外层斜率要改在内层的输出处取。'
        '第三行输入一，反双曲余弦有值。斜率列只填写严格大于一的位置。'
        '留意最后一行幂的底数先舍入为一。末行另列自然底数作为参照。'
        '左列和右列各自稳定，结果却不同。最后一列始终为零。'
        '最高项给出十二阶导数的值。最后一行还多求了一次导数。'
    };
    expected = {
        'x u du dF dG -1 1 -2 -5.4366 -2.3504 0 0 0 0.0000 0.0000 1 1 2 5.4366 2.3504'
        'x q miss ok -1.0 -5.4366 2.7183 1 0.0 0.0000 1.0000 1 0.5 1.2840 1.2840 1 1.0 5.4366 2.7183 1'
        'x prod ratio comp dv 1 9 -7 8 2 2 24 -1 10 4'
        'x ok slope -1 0 NaN 0 0 NaN 1 0 NaN 2 1 0.5774'
        'n b==1 power 10 0 2.593742 100000 0 2.718268 1e+18 1 1.000000 exp(1): 2.718282'
        'h left right mid 0.100 -1 1 0 0.010 -1 1 0 0.001 -1 1 0'
        'degree 12 D12 479001600 D13 0'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'review3.m'),notes,expected, ...
        '第二篇 第 3 章复习',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('REVIEW3_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    evalc(code);
    switch index
        case 1
            assert(dF(1)==-dF(3) && dG(2)==0 && abs(dG(3)-exp(1)+exp(-1))<1e-14)
        case 2
            assert(all(ok) && isequal(find(abs(q-miss)<1e-7),3))
        case 3
            assert(isequal(p,[9 24]) && isequal(q,[-7 -1]) && isequal(at,[8 10]))
        case 4
            assert(all(isnan(d(1:3))) && abs(d(4)^2-1/3)<1e-14)
        case 5
            assert(p(1)<p(2) && abs(p(2)-exp(1))<2e-5 && p(3)==1)
        case 6
            assert(all(l==-1 & r==1 & q==0))
        case 7
            assert(p==factorial(12) && polyder(p)==0)
    end
end
