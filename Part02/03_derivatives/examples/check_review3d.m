function [blocks,outputs,logText] = check_review3d()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '每行检查一个边界的两侧。负号表示通过，正号表示超出允许误差。'
        '把同一步长交给两种算法。末行用实际增量减去微分。'
        '宽度下限与上限造成的面积改变不对称。用绝对值较大的一端验收。'
        '直接相减在末行得到零。对照改写后的数值，再回到极限计算。'
        '截距保留正负号。四个象限的切点给出四对截距，末列长度相同。'
        '第一列仍按毫秒报时。两端电压相等，瞬时变化率却方向相反。'
        '每行对应一次读数。末行上端越出反算范围，微分却仍有数值。'
    };
    expected = {
        'boundary L R -0.2355497 1 -1 0.4014453 -1 1'
        'dy -0.900 change -0.841 rest 0.059'
        'estimate 10.2832 ends -10.2675 10.2989 pass 0'
        'x direct rewrite 0.001 0.124984 0.124984 1e-08 0.000000 0.125000'
        'a b length 4.0 6.928 8.000 -4.0 6.928 8.000 -4.0 -6.928 8.000 4.0 -6.928 8.000'
        'ms V V/s err_V/s 1 0.840 639.700 0.00277 3 2.000 -0.000 0.00000 5 0.840 -639.700 0.00277'
        '单位 Ω mid est lo hi 1000 12.1212 -12.0482 12.20 32000 3300 -3000 3666.67 329000 330000 -165000 NaN'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'review3d.m'),notes,expected, ...
        '第二篇 第 3 章复习',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('REVIEW3D_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [A,R,U,V,a,b,change,d,dx,dy,est,f] = deal([]);
    [gap,h,hi,l,lo,mid,ms,ok,p,q,r,t] = deal([]);
    [tau,tc,u,v,w,x,y,z] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(a<0 && b>0 && max(abs(gap(z)))<1e-12 && isequal(l,[1 -1]) && isequal(r,-l))
        case 2
            assert(abs(change-dy-6*dx^2-dx^3)<1e-14)
        case 3
            assert(d<10.29 && z(2)>10.29 && abs(z(2)-d-pi*b^2/8)<1e-12)
        case 4
            assert(p(2)==0 && abs(q(2)-1/8)<1e-8 && abs(p(1)-q(1))<1e-5)
        case 5
            assert(max(abs(x./a+y./b-1))<1e-14 && max(abs(d-8))<1e-14)
        case 6
            assert(abs(d(1)+d(3))<1e-10 && d(1)>630 && d(2)==0 && max(abs(q-d))<0.01)
        case 7
            assert(isequal(mid,[1000 32000 329000]) && hi(2)>est(2) && isnan(hi(3)) && lo(3)==-165000)
    end
end
