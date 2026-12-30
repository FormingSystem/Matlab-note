function [blocks,outputs,logText] = check_extra3()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '先检查第一行。两处斜率相同，两个截距却相差 3.75。只保留末列为 1 的行。'
        '每一行对应一条直线。最后三列依次核对两个高度差和第二个切点的斜率差。'
        '竖着跟踪同一个参数。第三种参数出现两次变号，第四种在 z 为 1 处只碰到零。'
        '三种参数在同一横坐标处取值。对照残差与斜率差，留意浮点小量和数学上的零。'
    };
    expected = {
        'a d m b1 b2 db ok 1 -0.25 2 1 -2.75 3.75 0 -2 0.50 -4 -2 -2 0 1 2 -0.50 4 -2 -2 0 1'
        'm b a d u v s -4 -2 -2 0.5 0 0 0 4 -2 2 -0.5 0 0 0'
        'z neg zero pos edge -1 -0.3 -0.3 -0.4 -0.4 0 0.1 0.0 -0.1 -0.1 1 0.6 0.3 0.1 0.0 2 1.4 0.7 -0.1 -0.2 5 16.5 1.7 -13.2 -16.5'
        'c R d 0.1225039 3.33e-04 7.17e-04 0.1226265 0.00e+00 0.00e+00 0.1227491 -3.33e-04 -7.17e-04'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'extra3.m'),notes,expected, ...
        '第二篇 第 3 章附加题',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('EXTRA3_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [R,a,b,b1,b2,c,d,db,edge,m,ok,s] = deal([]);
    [u,v,x,z] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(isequal(ok,logical([0 1 1])) && isequal(db,[3.75 0 0]))
        case 2
            assert(isequal(m,[-4 4]) && all([u v s]==0) && all(b==-2))
        case 3
            assert(isequal(size(R),[5 4]) && isequal(sign(R(:,3)),[-1;-1;1;-1;-1]) && abs(R(3,4))<2e-15)
        case 4
            assert(R(1)>0 && abs(R(2))<1e-14 && R(3)<0 && abs(d(2))<1e-14)
    end
end
