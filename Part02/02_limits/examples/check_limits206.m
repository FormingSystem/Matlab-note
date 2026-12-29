function check_limits206(folder)
% 核对 2.6 的数值清单、函数图和两份日志。可选一个新的导出目录。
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
    [blocks,~,logText] = check_infinity206();
    matchLog(assets,'infinity206',logText)
    assert(numel(blocks)==40)
    for k = 1:numel(blocks)
        checkNumber(blocks(k).code,k)
    end
    check_data_lab(@check_infinity206,@infinity206_lab,'infinity206',numericDir)
    matchLog(assets,'graph206',check_graph206(graphDir))
    disp('LIMITS206_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function checkNumber(source206,section206)
    y = [];  % 清单执行时写入 y，后面按行读取
    evalc(source206);
    switch section206
        case 1  % 走向零和远离零
            assert(isequal(u,[1 4 16 64 256]) && all(u.*v==1))
        case 2  % 两端各自离目标多远
            assert(isequal(y(1,:),y(2,:)) && d(2,1)==-2 && d(2,5)<0 && abs(d(2,5)+4e-8)<1e-15)
        case 3  % 断笔和删点
            assert(isequaln(y,[-.25 -1 NaN 1 .25]) && isequal(z(2:3),[-1 1]))
        case 4  % 负数的实立方根
            assert(max(abs(u-[-2 -10 2 10]))<1e-12 && imag(w)>0)
        case 5  % 先除后算的有理式
            assert(all(isnan(u(3:4))) && all(v(3:4)==1.5) && abs(v(2)-290/204)<1e-14)
        case 6  % 根号提出绝对值
            assert(max(abs(y-b))<1e-14 && all(y(1:2)<0) && all(a>0))
        case 7  % 两个大数相减
            assert(a(2)==0 && isinf(a(3)) && isinf(b(4)) && abs(c(1)-2)<1e-14 && abs(c(2)-8e-10)<1e-24 && c(3)>0 && c(4)==2e10)
        case 8  % 把单侧方向送入反正切
            assert(isequal(u,[20 2000 -2000 -20]) && v(2)>1.57 && v(3)<-1.57)
        case 9  % 指数的两端
            assert(v(2)>0 && v(3)==0 && isinf(v(4)) && v(5)>1e40)
        case 10  % 两个对数作差
            assert(abs(v(3)-log(3))<1e-15 && abs(v(1)-log(31/12))<1e-14)
        case 11  % 错开四分之一个周期
            assert(max(abs(a))<1e-11 && all(b>.999) && all(c<-.999))
        case 12  % 比较两个增长量
            assert(c(1)>1 && c(2)<1 && c(6)>10000)
        case 13  % 两端的符号
            assert(isequal(p,[10300 130 70 9700]) && isequal(sign(q),[1 1 -1 -1]))
        case 14  % 界点内外的偏差
            assert(isequal(ok,logical([1 0 0 1 1 1])) && nnz(k)==1)
        case 15  % 第一次进入以后又离开
            assert(~all(a(2:5)) && b && ~c && a(2) && ~a(3))
        case 16  % 左右两端的严格不等号
            assert(isequal(find(d<e),[1 6]) && all(d([2 5])==e))
        case 17  % 输出要高于还是低于门槛
            assert(isequal(y,[54 16 -16 -54]) && nnz(y<-M)==1 && nnz(y>M)==1)
        case 18  % 同一个比值用两种格式显示
            assert(isequal(y(1:4),[0 1/3 4/9 1/3]) && all(diff(y(3:7))<0) && y(7)>0 && y(7)<1e-14)
        case 19  % 把加法移入对数计算
            assert(isequal(k,[false false false false true]) && a(5)==1 && abs(y(5)-exp(2))<1e-12 && all(abs(y(3:4)-7.3891)<0.00005))
        case 20  % 先缩放再求商
            assert(a(1)==17 && max(abs(a(1:3)-b(1:3)))<1e-13 && isinf(p(4)) && isinf(q(4)) && isnan(a(4)) && b(4)==3)
        case 21  % 零和负数要分开处理
            assert(isequal(isnan(y),[true true false false false]) && y(3)==3 && y(4)==-17/11 && y(5)>-2 && y(5)<-1.99)
        case 22  % 平方未溢出时继续检查乘积
            assert(a(1)==-12/25 && all(abs(a(1:3)-b(1:3))<1e-12) && isfinite(v(4)) && isnan(a(4)) && b(4)==6)
        case 23  % 同一根式分别取正负输入
            assert(max(abs(p-b))<1e-12 && all(a<0) && all(p(1:2)>0) && all(p(3:4)<0))
        case 24  % 先取倒数再乘方
            assert(isnan(y(3)) && all(isfinite(z)) && abs(z(1)+400030/20001)<1e-12 && z(3)==2*x(3))
        case 25  % 同一个根式先减还是先加
            assert(y(3)==0 && abs(z(1)-sqrt(19)+4)<1e-14 && abs(z(3)*1e9-.375)<1e-14)
        case 26  % 把采样点错开一个单位
            assert(all(y>=2) && all(z<0) && y(1)==2+exp(-2) && z(1)==exp(-3)-2)
        case 27  % 缩放指数商
            assert(y(1)==.2 && abs(z(2)-y(2))<1e-14 && isnan(y(3)) && z(3)==-.5 && u(3)==0)
        case 28  % 按输入符号选择指数商
            assert(isequal(y([1 3 5]),[-1 -1/3 1]) && all(u<=1) && abs(y(2)-(1-2*exp(6))/(1+2*exp(6)))<1e-14)
        case 29  % 分离对数中的增长项
            assert(abs(z(1)-log(5/3))<1e-14 && isinf(y(3)) && abs(z(3)-200*log(10)+log(2))<1e-12)
        case 30  % 横坐标成倍增加
            assert(isequal(x([1 5]),[4 65536]) && max(abs(d-(n+1)*log(2)))<1e-13 && all(diff(y)>0))
        case 31  % 先计算相对负三的偏差
            assert(all(d>0 & d<2./u) && abs(y(1)-(sqrt(1373)-40))<1e-13 && d(4)<1e-6)
        case 32  % 另存与四的差
            assert(all(abs(d)<2./b) && abs(d(3))<.00005 && d(3)~=d(4) && abs(4+d(1)-(sqrt(6890)-sqrt(6245)))<1e-12)
        case 33  % 正负取样两两配对
            assert(abs(a(1)+sqrt(409)/12)<1e-14 && abs(b(1)-sqrt(409)/8)<1e-14 && all(a<0 & b>0) && abs(a(4)+2)<5e-5 && abs(b(4)-2)<5e-5)
        case 34  % 约去因子前后核对同一输入
            assert(isequaln(y,[-2/3 0 NaN 2/3]) && isequal(z,[-2/3 0 2/5 2/3]))
        case 35  % 先消去会溢出的公共因子
            assert(isnan(raw(3)) && lo(3)==4 && all(hi>4) && abs(hi(1)-4*sqrt(5))<1e-13 && max(abs(lo(1:2)-raw(1:2)))<1e-13)
        case 36  % 用容量核对浓度预测
            assert(isequal(v,[6 12 15 60]) && isequal(c,[0 6 7.2 10.8]) && isequal(ok,logical([1 1 1 0])))
        case 37  % 把左侧范围与误差分开查
            assert(isequal(x,[-16 -17 -32 -33]) && isequal(find(k),[2 4]) && all(ok) && all(d>0))
        case 38  % 界点和输入是否分别合格
            assert(isequal(find(k),[3 4]) && isequal(ok,k) && d(2)==0.03 && ~any(k(1:2)))
        case 39  % 让每个门槛得到正的界点
            assert(isequal(size(u),[1 3]) && isequal(u(1:2),[1 1]) && abs(u(3)-4.605170186)<1e-9 && all(ok))
        case 40  % 换元时保留倒数的符号
            assert(isequal(sign(t),[-1 -1 1 1]) && max(abs(y-z))<1e-13 && y(1)>y(2) && all(y<3))
    end
end
