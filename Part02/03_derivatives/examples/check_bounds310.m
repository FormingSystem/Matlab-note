function [blocks,outputs,logText] = check_bounds310()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '先作无符号减法，负差已经丢失。先转为双精度，才得到向左一步的偏移。'
        '正方向向右。两次经过同一摆角，速度方向相反，切向加速度都向左。'
        '第一行是幂式计算结果的虚部。第二行使用实立方根，微分等于十二分之一。'
    };
    expected = {
        'cast after = +0 cast before = -1'
        'v_m/s a_m/s^2 +0.2 -0.854998 -0.2 -0.854998'
        'imag(power) = -0.072169 real dy = 0.08333333'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'bounds310.m'),notes,expected, ...
        '第二篇 3.10　三个对照实验',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('BOUNDS310_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [raw,a,bad,good,theta,v,g,acc,x,dx,n,p,u,dy] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(isa(raw-a,'uint8') && bad==0 && good==-1)
        case 2
            assert(prod(v)<0 && acc<0 && abs(acc+g*sind(5))<1e-12)
        case 3
            assert(imag(p)~=0 && u==-2 && dy==1/12)
    end
end
