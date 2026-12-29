function check_chapter2_review(folder)
% 核对第 2 章复习的数值清单、函数图和两份日志。可选一个新的导出目录。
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
    [blocks,~,logText] = check_review2();
    matchLog(assets,'review2',logText)
    assert(numel(blocks)==33)
    independentChecks(blocks)
    check_data_lab(@check_review2,@review2_lab,'review2',numericDir)
    matchLog(assets,'graph2rev',check_graph2rev(graphDir))
    disp('CHAPTER2_REVIEW_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function independentChecks(blocks)
    for i = 1:numel(blocks)
        verifyOne(blocks(i).code,i)
    end
end

function verifyOne(sourceR,numberR)
    % 先声明将按下标读取的数组名，避免被解析成同名函数。
    y = [];
    evalc(sourceR);
    switch numberR
        case 1
            assert(isequal(v,[2 2]) && isequal(diff(t),[1 1]))
        case 2
            assert(all(m==2) && isequal(n,1+h.^2) && all(n(2:3)<1.5))
        case 3
            assert(max(abs(q.*v-u))<1e-12 && max(abs(r.^2-u))<1e-12)
        case 4
            assert(isnan(raw(2)) && isequal(filled,x+1))
        case 5
            assert(isequal(u([1 5]),v([1 5])) && u(3)==2 && ~any(v==2))
        case 6
            assert(isequal(q,3+h))
        case 7
            assert(isequal(v,[-1 1]))
        case 8
            assert(a==2 && b==2 && isequal(v,[3.5 4.5]))
        case 9
            assert(isnan(u(2)) && v(2)==-8 && isequal(u([1 3]),v([1 3])))
        case 10
            assert(max(abs(y(2,:)-y(3,:)))<1e-14 && abs(y(2,1)-y(4,1))>.1)
        case 11
            assert(isnan(f(2)) && g(2)==4/3 && isinf(g(4)) && f(5)==0)
        case 12
            assert(q(3)==0 && p(3)==12 && u(3)==2 && isequal(p(1:2),q(1:2)))
        case 13
            assert(t(3)>9 && z(3)==16 && q(3)==0 && p(3)==1/8)
        case 14
            assert(all(isinf(f([1 4]))) && max(abs(g([1 4])-[-1 1]/3))<1e-14)
        case 15
            assert(u(3)==0 && v(3)>0 && isfinite(log(v(3))))
        case 16
            assert(r(2)==x(2) && isinf(r(3)) && q(3)==0 && all(p(2:3)==3))
        case 17
            assert(isnan(y(3)) && all(abs(y(k))<=x(k).^2))
        case 18
            assert(isequal(find(k),[2 4]) && all(r(k)<e) && r(1)==e)
        case 19
            assert(isreal(y) && isequal(abs(y)<e,k) && y(1)==-.5)
        case 20
            assert(p(1) && ~q(1) && r(1)==265/256 && all(r(q)<e))
        case 21
            assert(isequal(find(b),3) && y(3)>M && y(4)==M && all(isnan(y(1:2))))
        case 22
            assert(isequal(find(k),[2 4]) && all(y(k)==0))
        case 23
            assert(u(1)>v(1) && u(5)<v(5))
        case 24
            assert(isequal(z-y,3*(x+1).^2))
        case 25
            assert(all(err==0) && b(1)~=b(2) && all(m==-1.5))
        case 26
            assert(isequal(ds./h,2-2*h) && s(3)==s(0))
        case 27
            assert(q(1)<m(1) && m(2)<q(2) && abs(m(1)+1/60)<1e-14)
        case 28
            assert(max(abs(d-.12*h-.0005*h.^2))<1e-13 && d(1)>2*d(2))
        case 29
            assert(isequaln(m,[10 NaN -10]) && isequaln(y,[5 NaN 5]))
        case 30
            assert(isequal(m,[-5 -7.5 -7.5 -2.5 -5 -10]))
        case 31
            assert(isequal(I,[1 2]) && sum(dQ)/sum(dt)==1.75 && mean(I)==1.5)
        case 32
            assert(~any(bad) && e(2)==7 && ~inside(2))
        case 33
            assert(isequal(a,[-1 0 -1 0]) && all(b==0))
        otherwise
            error('新清单需要补充独立检查。')
    end
end
