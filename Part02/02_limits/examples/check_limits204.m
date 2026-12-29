function check_limits204(folder)
% 核对 2.4 的数值清单、函数图和两份日志。可选一个新的导出目录。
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
    [blocks,~,logText] = check_strict204();
    matchLog(assets,'strict204',logText)
    assert(numel(blocks)==34)
    for k = 1:numel(blocks)
        checkNumber(blocks(k).code,k)
    end
    check_data_lab(@check_strict204,@strict204_lab,'strict204',numericDir)
    matchLog(assets,'graph204',check_graph204(graphDir))
    % D19 的数学半径严格为正，双精度近似值却会下溢。
    assert(1e-300/abs(1e30)==0)
    disp('LIMITS204_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumber(source204,section204)
    % 预先声明供下标 end 使用的名字，避免被解析成同名函数。
    x = 0; y = 0;
    evalc(source204);
    switch section204
        case 1  % 截距与两种误差算法
            assert(v(4)==8 && e(4)==0 && abs(b(4)-1.25e-19)<1e-33 && b(2)>.01 && b(3)<.01)
        case 2  % 给原表补一笔
            assert(isequal(find(take),[3 4 5]) && isequal(find(bad),5))
        case 3  % 另给直线上的一个点值
            assert(y(3)==6 && e(3)==3 && all(e(h>0)==2*h(h>0)))
        case 4  % 把三档要求换成半径
            assert(isequal(d,[.5 .25 .0625]) && all(2*e==tol))
        case 5  % 逐点筛选再作整体判断
            assert(isequal(z,[1.875 2.125]) && all(err==.25) && ok)
        case 6  % 只换输入条件
            assert(isequal(sum(m,2),[0;3;4;2]) && p && all([]))
        case 7  % 两条水平线的局部交点
            assert(.85<u && u<.86 && 1.21<v && v<1.22 && max(abs(f(x)-[3.5 2.5]))<1e-12)
        case 8  % 比较两个候选半径
            assert(u(1)<.5 && u(2)>.5 && all(v<.5))
        case 9  % 斜率为负的直线
            assert(isequal(find(m),[2 4]) && isequal(find(p),2:4) && y(1)==5.5)
        case 10  % 平方的两个限制
            assert(isequal(d,[.1 1 1]) && abs(x-2)<raw(3) && abs(x^2-4)>tol(3))
        case 11  % 同一组横坐标分成左右两侧
            assert(isequal(find(left),1) && isequal(find(right),5) && all(x(2:4)==2) && z==2.125)
        case 12  % 两项误差同向
            assert(isequal(e,3*h) && e(3)>1 && all(t(2:3,3)<1) && d==.25)
            % 换成负偏移、中心、舍回中心的微小偏移和一个合格点。
            varied = strrep(source204,'[0.125 0.25 0.375]','[-0.375 0 eps(1)/4 -0.125]');
            evalc(varied);
            assert(isequal(t(5,1:4),[0 0 0 1]) && e(1)==1.125 && h(3)>0 && x(3)==1)
        case 13  % 提高正门槛
            assert(isequal(f(-d/2),4*M) && all(f(d)==M))
        case 14  % 负门槛和中心点
            assert(y(3)==-Inf && ~m(3) && all(y(m)<N) && y(5)==N)
        case 15  % 对数值表作一次反查
            assert(isequal(d,[.01 1 2]) && isequal(q,[.1 1 2]))
        case 16  % 折线的右半边是否漏检
            assert(isequal(x(old),1.5) && isequal(x(ok),[1.5 2.25 2.5]) && isequal(x(bad),2.5) && y(2)==4)
        case 17  % 根号外的误差折回横轴
            assert(isequal(d,[1.75 2.25]) && isequal(sqrt(x),b))
        case 18  % 平方曲线的两侧余量
            assert(all(abs(x.^2-b)<1e-13) && d(2)<d(1) && min(d)>0.23 && min(d)<0.24)
        case 19  % 指数商在很小的偏移处
            assert(isnan(a(3)) && all(abs(b-(1+exp(x)))<1e-13) && all(abs(a(1:2)-b(1:2))<1e-13))
        case 20  % 焊盘半径的两侧余量
            assert(d(2)<0.02 && d(2)>0.019 && d(1)>0.02 && pi*abs(u^2-1)>0.04*pi)
        case 21  % 同样的功率变化量
            assert(isequal(inside,logical([1 1 1 0])) && all(abs(v-[-0.7975 -0.781599 0.786401 0.8025])<1e-12))
        case 22  % 误差缩小十倍
            assert(isequal(d,[0.0625 0.00625]))
        case 23  % 逐行配对三个容差
            assert(isequal(size(r),[4 3]) && all(abs(e-tol/2)<1e-13) && all(e<tol))
        case 24  % 负斜率交换两条带边
            assert(isequal(y,[2.25 2.125 1.875 1.75]) && isequal(v,logical([0 1 1 0])) && isequal(u,v))
        case 25  % 固定半径再缩小容差
            assert(all(abs(x+8)<1) && all(e==0.1875) && all(u) && ~any(v))
        case 26  % 孔点与补点分开算
            assert(isnan(y(2)) && isequal(u,[4.875 5 5.125]) && isequal(y([1 3]),u([1 3])))
        case 27  % 先筛出右侧再开四次根
            assert(isequal(k,[false false true false]) && u==257/256 && y==0.25)
        case 28  % 修复链式比较后再追加一个点
            assert(all(old) && isequal(k,[false true true false true]) && isequal(find(bad),5) && e(5)==19)
        case 29  % 两种算法求同一半径
            assert(d(3)==0 && s(3)==2.5e-17 && max(abs(s.*(s+4)-u))<1e-14)
        case 30  % 用右侧交点检验图估半径
            assert(abs((1+d)^3+2*(1+d)-3.5)<1e-13 && abs(E(-d))<b && E(z(1))<b && E(z(3))>b)
        case 31  % 倒数在两侧的误差
            assert(isequal(v,[3.5 2.5]) && max(abs(e-[1/21 1/15]))<1e-15)
        case 32  % 比较较大和较小的半径
            assert(isequal(y,[-0.5 -0.125 0.5 2]) && isequal(find(p),4) && ~any(q))
        case 33  % 区间端点和输出等号
            assert(isequal(y,[2304 36864 36864 2304]) && isequal(k,p) && nnz(k)==2)
            threshold = 1e-308;
            radius = 9^(1/4)./threshold.^(1/4);
            assert(isinf(9./threshold) && abs(radius/1e77-sqrt(3))<1e-14)
        case 34  % 正半径在机器上舍入成零
            assert(d(3)==0 && all(d(1:2)>0) && max(abs(log(2*d(1:2))-b(1:2)))<1e-13)
    end
end
