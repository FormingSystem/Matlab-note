function [blocks,outputs,logText] = check_extra3a()
% 只取首个输出时解析清单供图窗选用。其余调用核对逐段及整份运行。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = derivatives301_path(); %#ok<NASGU>
    notes = {
        '每行依次读切点横坐标、底角顶点横坐标和对应腰长，末行单列底边长。'
        '中行在共同切点，两端两行按相同横坐标比较两曲线和切线各自的高度。'
        '第一行比较联立得到的横坐标和中点横坐标，第二行回代两条切线验高度。'
        '每行先读弧度数，再比较从原分式算出的中心差商和化简后求得的导数。'
        '前三行以不同弧度步长估算二阶导数，末行用求导公式在同一基点直接算。'
        '前两行比较两侧的差商，末行输入仍非零，直接相减和用立方差改写的结果已经分开。'
        '左列角度用反正弦求，右列角度用反正切求。末行核对最后一次反正弦的输入。'
        '每行从车的位置算到目标的横向位移。末列都达到目标高度，第三列却有正有负。'
        '首列是求导阶数，中列直接代入高阶公式，末列更新正弦和余弦的系数后再代值。'
        '首列是加法后的实际增量，末行两点重合，原商和约分后的算式给出不同结果。'
        '首末两行在圆盘左右端点，中间一行在圆底，第二行和第四行给出两处接触位置。'
    };
    expected = {
        't x_base side -0.86603 -1.58771 3.17543 0.86603 1.58771 3.17543 base = 3.17543'
        'x f g line 0.5 1.125 1.250 0.500 1.0 1.000 1.000 1.000 1.5 2.375 2.250 1.500'
        'x = 1, midpoint = 1 y1 = -5, y2 = -5'
        'x(rad) diff formula 0.2618 -1.00000 -1.00000 0.5236 1.00000 1.00000'
        'h(rad) second 0.0100 56.08145 0.0010 56.00081 0.0001 56.00001 formula = 56.00000'
        'x direct factored -1e-02 0.66815 0.66815 1e-02 0.66519 0.66519 1e-18 0.00000 0.66667'
        'x asin(rad) atan(rad) -1 -1.301760336 -1.301760336 0 0.000000000 0.000000000 1 1.301760336 1.301760336 10 1.570796327 1.570796323 last tanh == 1: 1'
        't(m) y(m) dx(m) hitY(m) -50 25 125 -100 200 400 -125 -100'
        'n formula updated 1 -1.73205 -1.73205 2 -8.00000 -8.00000 3 110.85125 110.85125 4 512.00000 512.00000'
        'x-a raw reduced -1e-02 23.95668 23.95668 1e-02 24.04334 24.04334 1e-04 24.00043 24.00043 0e+00 NaN 24.00000'
        'x low gap -2.00000 2.50000 0.50000 -1.73205 1.50000 0.00000 0.00000 0.50000 0.50000 1.73205 1.50000 0.00000 2.00000 2.50000 0.50000'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'extra3a.m'),notes,expected, ...
        '第二篇 第 3 章附加题',nargout~=1,here);
    if nargout ~= 1
        for index = 1:numel(blocks)
            verifyCase(blocks(index).code,index)
        end
        fprintf('EXTRA3A_OK sections=%d\n',numel(blocks))
    end
end

function verifyCase(code,index)
    [A,F,L,R,a,alt,b,base,d,dx,f,g] = deal([]);
    [gap,h,hitY,lineY,low,m,mid,n,num,p,q,r] = deal([]);
    [raw,s,side,t,u,v,x,y,z] = deal([]);
    evalc(code);
    switch index
        case 1
            assert(max(abs([base side]-11/(2*sqrt(3))))<1e-12 && all(abs(y-1.25)<1e-12) && b(1)==b(2))
        case 2
            assert(isequal(f-g,[-0.125 0 0.125]) && all(z(:,2)==1) && all(g>=lineY) && all(f>=lineY))
        case 3
            assert(u==1 && u==mid && all(v==-5) && isequal(d,[2 -14]))
        case 4
            assert(max(abs(q-[-1 1]))<1e-8 && max(abs(d-[-1 1]))<1e-12)
        case 5
            assert(abs(d-56)<1e-12 && abs(q(1)-56.08145)<1e-5 && abs(q(end)-56)<2e-5)
        case 6
            assert(v(3)==b && raw(3)==0 && abs(alt(3)-2/3)<1e-14 && max(abs(raw(1:2)-alt(1:2)))<1e-12 && alt(1)>2/3 && alt(2)<2/3)
        case 7
            assert(max(abs(L(1:3)-R(1:3)))<1e-14 && s(end)==1 && abs(L(end)-R(end)-4.1223e-9)<1e-12)
        case 8
            assert(max(abs(t-[-50 200]))<1e-10 && max(abs(hitY+100))<1e-10 && isequal(dx>=0,[true false]) && all(t>=-100))
        case 9
            assert(max(abs(d-r))<1e-11 && max(abs(r-[-sqrt(3) -8 64*sqrt(3) 512]))<1e-11)
        case 10
            assert(max(abs(q(1:3)-v(1:3)))<1e-8 && q(1)<24 && q(2)>24 && x(4)==a && isnan(q(4)) && v(4)==24)
        case 11
            assert(max(abs(gap-[0.5 0 0.5 0 0.5]))<1e-14 && max(abs(low([2 4])-1.5))<1e-14 && 2-sqrt(3)<0.5)
    end
end
