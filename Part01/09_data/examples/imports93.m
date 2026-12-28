%% 【01】 三行数据读成什么
f = "id93.csv";
T = readtable(f);
disp(size(T))
disp(class(T.tag))
disp([T.tag T.V])

%% 【02】 读完以后再转成字符串
T = readtable("id93.csv");
s = string(T.tag);
disp(s(1))
disp(s(2))
disp(s(1) == s(2))

%% 【03】 指定文本的存储类型
f = "id93.csv";
T = readtable(f,"TextType","string");
disp(class(T.tag))
disp(T.tag(1))

%% 【04】 检查推断的列类型
f = "id93.csv";
o = detectImportOptions(f,"Delimiter",",");
disp(o.VariableNames{1})
disp(o.VariableTypes{1})
disp(o.VariableNamesLine)
disp(o.DataLines)

%% 【05】 指定类型后重新读取
f = "id93.csv";
o = detectImportOptions(f);
T = readtable(f,o);
p = setvartype(o,"tag","string");
U = readtable(f,p);
disp(class(T.tag))
disp(class(U.tag))
disp(U.tag)
disp(U.tag(1) == U.tag(2))

%% 【06】 按名字选取一列
f = "id93.csv";
o = detectImportOptions(f);
o = setvartype(o,"tag","string");
o.SelectedVariableNames = "tag";
T = readtable(f,o);
disp(size(T))
disp(T.Properties.VariableNames{1})
disp(T.tag(1))

%% 【07】 跳过文件说明
f = "bad93.csv";
o = detectImportOptions(f,"NumHeaderLines",1);
disp(o.VariableNamesLine)
disp(o.VariableNames{2})
disp(o.VariableTypes{2})
disp(o.DataLines)

%% 【08】 查看五帧的行号
f = "frames93.csv";
o = detectImportOptions(f);
disp([o.VariableNamesLine o.VariableUnitsLine])
disp(o.DataLines)
T = readtable(f,o);
disp(size(T))
disp(isempty(T.Properties.VariableUnits))

%% 【09】 把第二行作为单位
f = "frames93.csv";
o = detectImportOptions(f);
o.VariableNamesLine = 1;
o.VariableUnitsLine = 2;
o.DataLines = [3 Inf];
o = setvartype(o,"tag","string");
o = setvartype(o,["ms","A","B"],"double");
o = setvaropts(o,["A","B"],"TreatAsMissing","NA");
T = readtable(f,o);
disp(T.Properties.VariableUnits{3})
disp(T.tag(2))
disp(T{2:3,["ms","A","B"]})

%% 【10】 先把原始记号当作文字读
f = "bad93.csv";
o = detectImportOptions(f,"NumHeaderLines",1);
o = setvartype(o,["tag","A"],"string");
R = readtable(f,o);
disp(R.A)
disp((R.A == "NA").')

%% 【11】 两种来源都得到缺失值
f = "bad93.csv";
o = detectImportOptions(f,"NumHeaderLines",1);
o = setvartype(o,"A","double");
o = setvaropts(o,"A","TreatAsMissing","NA");
o.MissingRule = "fill";
disp(o.ImportErrorRule)
T = readtable(f,o);
disp(T.A)

%% 【12】 允许缺测，拒绝转换错误
f = "bad93.csv";
o = detectImportOptions(f,"NumHeaderLines",1);
o = setvartype(o,"A","double");
o = setvaropts(o,"A","TreatAsMissing","NA");
o.MissingRule = "fill"; o.ImportErrorRule = "error";
o.DataLines = [3 4];
T = readtable(f,o);
disp(T.A)
o.DataLines = [3 5];
try
    U = readtable(f,o);
catch err
    code = "ImportErrorRuleError";
    disp(endsWith(err.identifier,code))
end

%% 【13】 先查工作表名
f = "cells93.xlsx";
disp(sheetnames(f))
T = readtable(f);
U = readtable(f,"Sheet","Meter");
disp([size(T) size(U)])
disp(U.Properties.VariableNames{1})

%% 【14】 看起来相同的两个单元格
f = "cells93.xlsx";
C = readcell(f,"Sheet","Meter","Range","A2:B3");
disp(class(C{1,1}))
disp(C{1,1})
disp(class(C{1,2}))
disp(C{1,2})

%% 【15】 连表头一起指定范围
f = "cells93.xlsx";
U = readtable(f,"Sheet","Meter","Range","A1:C3", ...
    "TextType","string");
disp(size(U))
disp(class(U.tag))
disp(class(U.shown))
disp(U.tag(1))
disp(U.shown(1))

%% 【16】 分开指定列名和数据范围
f = "cells93.xlsx";
o = detectImportOptions(f,"Sheet","Meter");
o.VariableNamesRange = "A1:C1";
o.DataRange = "A2:C3";
o = setvartype(o,["tag","shown"],"string");
T = readtable(f,o);
disp(T{:,["tag","shown"]})
disp(T.tag(1) == T.shown(1))

%% 【17】 核对编号和单位
f = "frames93.csv";
o = detectImportOptions(f);
o.VariableUnitsLine = 2;
o.DataLines = [3 Inf];
o = setvartype(o,"tag","string");
T = readtable(f,o);
ids = ["0041";"0042";"0043";"0044";"0045"];
u = string(T.Properties.VariableUnits);
disp(size(T))
disp(isequal(T.tag,ids))
disp(isequal(u,["id","ms","mA","mA"]))
D = readtable(f);
disp(isequal(string(D.tag),ids))

%% 【18】 逐格核对两路读数
f = "frames93.csv";
o = detectImportOptions(f);
o.DataLines = [3 Inf];
o = setvartype(o,"tag","string");
o = setvartype(o,["ms","A","B"],"double");
o = setvaropts(o,["A","B"],"TreatAsMissing","NA");
o.ImportErrorRule = "error";
T = readtable(f,o);
X = T{:,["ms","A","B"]};
ref = [0 2 5;2 NaN 7;3 8 0;6 5 NaN;8 9 4];
disp(isequaln(X,ref))
disp(T.tag(3))
disp(T.B(3))

%% 【19】 回查乙路的首笔越限
f = "frames93.csv";
o = detectImportOptions(f);
o.VariableUnitsLine = 2;
o.DataLines = [3 Inf];
o = setvartype(o,"tag","string");
o = setvartype(o,["ms","A","B"],"double");
o = setvaropts(o,["A","B"],"TreatAsMissing","NA");
o.ImportErrorRule = "error";
T = readtable(f,o);
k = find(isfinite(T.B) & T.B > 5,1);
assert(isscalar(k))
disp(T.tag(k))
disp(T{k,["ms","A","B"]})

%% 【20】 选区的左上角
f = "cells93.xlsx";
C = readcell(f,"Sheet","Meter","Range","B2:C3");
disp(size(C))
disp([C{1,1} C{1,2}])
disp(C{2,2})

%% 【21】 改正编号丢零的程序
f = "id93.csv";
o = detectImportOptions(f);
o = setvartype(o,"tag","string");
T = readtable(f,o);
k = find(T.tag == "0042");
disp(k)
disp(T.V(k))

%% 【22】 带缺测的功率
f = "bench93.csv";
o = detectImportOptions(f,"Delimiter",";");
o = setvartype(o,"code","string");
o = setvartype(o,["V","I"],"double");
o = setvaropts(o,"I","TreatAsMissing","NA");
o.MissingRule = "fill";
o.ImportErrorRule = "error";
T = readtable(f,o);
T.mW = T.V .* T.I;
disp(T.code)
disp(T.mW.')
