function check_secants201(folder)
% 核对 2.1 的 22 段数值清单、8 幅函数图和两份日志。可选一个新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    numericDir = '';
    graphDir = '';
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的导出目录。')
        [ok,message,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',message)
        numericDir = fullfile(folder,'numbers');
        graphDir = fullfile(folder,'graphs');
    end
    restore = limits902_path(); %#ok<NASGU>
    assets = fullfile(fileparts(fileparts(mfilename('fullpath'))),'assets');
    [blocks,~,logText] = check_tangent201();
    matchLog(assets,'tangent201',logText)
    assert(numel(blocks)==22)
    for k = 1:numel(blocks)
        checkNumber(k,blocks(k).code)
    end
    check_data_lab(@check_tangent201,@tangent201_lab,'tangent201',numericDir)
    matchLog(assets,'graph201',check_graph201(graphDir))
    disp('SECANTS201_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumber(number,source)
    % 每段清单用独立工作区，避免把上一段留下的量当成本段结果。
    % 下列名字由清单赋值，预先声明以区分索引、句柄调用与同名函数。
    rate = NaN; span = NaN; i = []; j = []; t = []; s = []; f = [];
    m = NaN; M = NaN; v = NaN; L = NaN; R = NaN;
    evalc(source);
    switch number
        case 1
            assert(isequal(t,[0 6]) && U(1)==6 && abs(U(2)-6/exp(2))<1e-14)
            assert(abs(rate-(exp(-2)-1))<1e-14 && rate~=(0.812-6)/6)
        case 2
            assert(a==2 && x==3 && dx==1 && dy==5 && m==5)
            assert(isequal(lineY([a x 0]),[5 10 -5]))
        case 3
            assert(isequal(size(m),[1 6]) && all(x~=a))
            assert(all(abs(m-(x+a))<1e-12) && all(m(h<0)<4) && all(m(h>0)>4))
            assert(isnan((f(a)-f(a))/(a-a)) && 2*a==4)
        case 4
            assert(g(0)==0 && g(1)==0 && g(0.5)<0 && g(1.5)>0)
            assert(all(abs(m-x.*(x-1))<1e-14) && m(end)==0)
        case 5
            assert(t(p)==3 && isequal(t(j),[0 2 4 6]))
            assert(isequal(size(m),[1 4]) && isequal(size(v),size(m)))
            % 固定点与动点可以反向取差。只有中间两条割线恰好对应相邻段。
            assert(isequal(m==v,[false true true false]))
            assert(abs(m(1)-(u(3)-u(1))/3)<1e-14 && abs(v(1)-(u(2)-u(1))/2)<1e-14)
            assert(abs(m(4)-(u(5)-u(3))/3)<1e-14 && abs(v(4)-(u(5)-u(4))/2)<1e-14)
        case 6
            ref = -2/exp(1);
            assert(all(L<ref & ref<R) && all(diff(R-L)<0))
            gap = R(end)-L(end);
            shownGap = round(R(end),6)-round(L(end),6);
            assert(abs(gap-0.000245253)<5e-10 && abs(shownGap-0.000246)<1e-14)
            assert(abs(M(end)-ref)<2e-8 && abs(M(end)-(exp(-2)-1))>0.1)
        case 7
            % 有效横差仍在时，两个函数值已经舍入成同一个数。再缩步才丢失横差。
            slope = dy./dx;
            assert(all(h>0) && abs(slope(1)-(4+dx(1)))<1e-6)
            assert(dx(3)>0 && dy(3)>0 && abs(slope(3)-4)>0.1)
            assert(x(4)>a && dx(4)>0 && dy(4)==0 && slope(4)==0)
            assert(x(5)==a && dx(5)==0 && dy(5)==0 && isnan(slope(5)))
        case 8
            assert(all(L==-1 & R==1 & C==0))
            % 仍跨过尖角，只把右端移远，差商不再为零。
            assert((f(4)-f(1))/(4-1)==1/3)
        case 9
            assert(p==3 && t(p)==2 && isequal(dt,[-2 -1 1 2]))
            assert(all(abs(m-[-3 -2.4 -1.6 -1.4])<1e-14))
            assert(abs(rate+2)<1e-14 && abs(-rate*1e-6/1e-3-0.002)<1e-16)
        case 10
            assert(isequal(dt,[1 2]) && abs(avg+1.9)<1e-14)
            assert(abs(span+5.2/3)<1e-14 && abs(weighted-span)<1e-14)
            assert(abs(avg-span)>0.1)
            % 只改时间间隔。两边用时相同后，两种估计应重新吻合。
            evalc(strrep(source,'[1 2 4]','[1 2 3]'));
            assert(isequal(dt,[1 1]) && abs(avg+2.6)<1e-14 && abs(span-avg)<1e-14)
        case 11
            assert(all(s(b)<60) && all(abs(v-(19.6+4.9*h))<1e-10))
            assert(all(diff(v)<0) && v(end)>19.6)
        case 12
            assert(all(abs(down-[19.11 20.09])<1e-12))
            assert(all(abs(down+up)<1e-12) && abs(mean(up)+19.6)<1e-12)
        case 13
            assert(p==3 && t(p)==4 && isequal(t(j),[0 2 6 8 10]))
            assert(isequal(m,[-12 -11 -8 -7 -6]) && rate==-9.5)
        case 14
            assert(isequal(t(i),[0 2 4]) && isequal(t(j),[8 4 6]))
            assert(isequal(v,[20.5 18 24]) && mean(v(2:3))==21 && c(3)/t(3)==45.5)
            % 改变计数起点，不改变任何一段的增量。
            evalc(strrep(source,'[120 146 182 230 284]','[0 26 62 110 164]'));
            assert(c(1)==0 && isequal(v,[20.5 18 24]) && c(3)/t(3)==15.5)
        case 15
            assert(f(a)==1 && all(x~=1 & x~=a))
            assert(all(abs(m+1./(x-1))<1e-12))
            assert(all(m(x<a)<-0.5) && all(m(x>a)>-0.5))
        case 16
            assert(abs(f(a))<1e-15 && all(abs(L-R)<1e-9))
            assert(abs(L(end)+pi/2)<1e-9 && abs(R(end)+pi/2)<1e-9)
        case 17
            assert(all(y(a+h)>0) && all(abs(v+29.4+4.9*h)<1e-10))
            assert(all(diff(v)>0) && v(end)<-29.4)
        case 18
            assert(isequal(s(a),[10 18 16]) && s(2)==s(4))
            assert(all(abs((L+R)/2-[8 0 -4])<1e-10))
            assert(L(2)>0 && R(2)<0)
        case 19
            assert(isequal(t(i),[1 2 3 2]) && isequal(t(j),[5 3 4 4]))
            assert(isequal(v,[5.25 5 6 5.5]) && mean(v(2:3))==v(4))
            assert((20-s(4))/(5-t(4))==v(4) && (20-s(2))/(5-t(2))==4.75)
        case 20
            assert(all(L<R) && L(end)<-3*pi && R(end)>-3*pi)
            assert(abs(v+3*pi)<1e-8 && v<0 && abs(v)>9)
        case 21
            assert(isequal(8*h,[-4 -2 -1 1 2 4]) && all(abs(m)<1e-13))
            assert(abs(f(a+1/16)-1)<1e-14 && abs(f(a-1/16)+1)<1e-14)
        case 22
            assert(all(h>0 & h<1/8) && all(diff(L)>0) && all(diff(R)>0))
            assert(all(abs(L-R)<1e-8) && L(1)==16 && R(1)==16)
            assert(abs(L(end)-8*pi)<3e-7 && abs(R(end)-8*pi)<3e-7)
    end
end
