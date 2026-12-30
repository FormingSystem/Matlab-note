function [blocks,outputs,logText] = check_hyp311b()
% 先核随书回显，再改变输入，防止错配和偶然相等。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '首行与末行恰好同值。换个横坐标再比，不能凭一处相等认定两条导数公式相同。'
        '两行都在四分之一处求斜率。交换对数和双曲正弦的次序，斜率也随之改变。'
        '第二行的负号来自内层。第三行的负号来自乘积求导后两个量的大小关系。'
        '输入是负数，三个斜率却都为正。第二行虽小，差商仍能分辨正负。'
        '两行斜率都为负。第一行来自内层的常数斜率，第二行来自负半轴上的位置。'
        '左列在负半轴，右列在正半轴。末列为一表示两处的差商都符合所设的检验条件。'
        '两行都用原式算差商，检验求导后留下的单项。不能在算差商前就删去原式中的项。'
        '上面两行比较斜率。最后三行改查原函数，直接用双曲正切拼出的分母变成了零。'
    };
    expected = {
        'id formula central H35 -7.25372 -7.25372 H36 -2.71828 -2.71828 H37 +1.29468 +1.29468 H38 -7.25372 -7.25372'
        'id formula central H39 +5.00000 +5.00000 H40 +4.32791 +4.32791'
        'id formula central H41 +0.83995 +0.83995 H42 -2.00000 -2.00000 H43 -0.20744 -0.20744'
        'id formula central H44 +0.52875 +0.52875 H45 +0.01373 +0.01373 H46 +0.74406 +0.74406'
        'id formula central H47 -1.11417 -1.11417 H48 -2.66667 -2.66667'
        'id left right ok H49 -3.70163 +3.70163 1 H50 -1.13949 +1.13949 1 H51 -1.41421 +1.41421 1'
        'id formula central H52 +0.54931 +0.54931 H53 +0.12468 +0.12468'
        'id formula central H54 +1.28403 +1.28403 H55 +1.29611 +1.29611 tanh(30) = 1 root = Inf exp(10) = 22026.46579'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'hyp311b.m'),notes,expected, ...
        '第二篇 3.11　双曲函数　练习 H35～H55',nargout~=1,here);
    if nargout ~= 1
        points = {'-0.25','0.7','0.31','0.4','0.25','[-0.4 0.25]','-0.2','-0.3'};
        for k = 1:numel(blocks)
            code = blocks(k).code;
            verify(code,k,false)
            other = regexprep(code,'^x = [^;]+;',['x = ' points{k} ';'],'once');
            assert(~strcmp(other,code))
            verify(other,k,true)
        end
        fprintf('HYP311B_OK sections=%d\n',numel(blocks))
    end
end

function verify(code,k,changed)
    [x,d,q,f,r] = deal([]);
    evalc(code);
    rows = [4 2 3 3 2 3 2 2];
    assert(isequal(size(d),[rows(k),numel(x)]) && isequal(size(d),size(q)))
    assert(isreal(q) && all(abs(q-d)<1e-7,'all'))
    switch k
        case 1
            assert((abs(d(1)-d(4))<1e-13)==~changed)
            assert(abs(d(2)+exp(-2*x))<1e-13)
        case 2
            assert(abs(d(1)-cosh(log(2*x))/x)<1e-13)
        case 3
            assert(x>1/4 && d(2)<0)
            assert(abs(d(3)-2*(2*sech(2*x)^3-sech(2*x)))<1e-13)
        case 4
            assert(sign(d(2))==-sign(x) && d(3)>0)
        case 5
            assert(d(1)<0 && sign(d(2))==sign(x))
        case 6
            assert(all(d(:,1)<0 & d(:,2)>0))
            % 偶函数的中心差商在尖角也为零，另外检查两侧斜率。
            h = 1e-4;
            slope = (f([-h h])-f(0))./[-h h];
            assert(max(abs(slope-[-2 2; -1 1; -2 2]),[],'all')<1e-6)
        case 7
            assert(all(sign(d)==sign(x)))
        case 8
            assert(abs(r(x)^(1/6)-exp(x))<1e-13)
            assert(isinf(r(10)) && isfinite(exp(10)))
    end
end
