% 创建T2SONFS系统
%T2SONFS = newT2SONFS(3, 3, 0.01, 0.01, 0.01, 0.01, 0.1);
% 定义输入输出变量的范围和模糊集参数
inputRange = [0 10];
outputRange = [-1 1];
mfParams = [1 5; 1 5]; % 每个输入变量有两个模糊集

% 创建T2SONFS模型
t2sonfs = newT2SONFS(2, 2, inputRange, outputRange, mfParams);

% 创建训练数据
x = [0.5, 0.3, 0.1; 0.7, 0.9, 0.2; 0.2, 0.4, 0.6];
y = [0.1, 0.9, 0.4; 0.8, 0.1, 0.5; 0.3, 0.5, 0.2];

% 训练T2SONFS系统
[T2SONFS, mse] = trainT2SONFS(T2SONFS, x, y, 100);

% 测试T2SONFS系统
xTest = [0.2, 0.5, 0.9];
yTest = evalT2SONFS(T2SONFS, xTest);
%在上述代码中，首先使用“newT2SONFS”函数创建一个新的T2SONFS系统，并指定系统的参数和初始权重。然后使用随机数据创建训练集，并使用“trainT2SONFS”函数训练T2SONFS系统。
%最后使用“evalT2SONFS”函数来进行测试，并将结果保存在“yTest”变量中。