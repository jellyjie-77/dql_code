function [T2SONFS, mse] = trainT2SONFS(T2SONFS, x, y, epochs)
%在上述代码中，首先获取T2SONFS系统的参数和权重，并定义学习速率。然后计算输入模糊集和输出模糊集的隶属度，
%并使用隶属度计算规则的置信度。接着使用“updateWeights”函数更新权重，并计算误差。最后计算MSE，
%并更新T2SONFS系统的参数和权重。
%请注意，上述代码只是示例，可能需要根据实际需求进行修改和优化。
    % 获取T2SONFS的参数和权重
    w = T2SONFS.W;
    d = T2SONFS.D;
    alpha = T2SONFS.Alpha;
    theta = T2SONFS.Theta;
    gamma = T2SONFS.Gamma;
    epsilon = T2SONFS.Epsilon;
    
    % 学习速率
    lr = T2SONFS.LearningRate;
    
    % 计算样本数和每个样本的特征数
    [m, n] = size(x);
    
    % 初始化误差和MSE
    error = zeros(1, m);
    mse = zeros(1, epochs);
    
    % 迭代训练
    for epoch = 1:epochs
        for i = 1:m
            % 计算输入模糊集的隶属度
            [inputMF, inputMFType] = calcInputMF(x(i, :), d, alpha, theta, gamma, epsilon);
            
            % 计算输出模糊集的隶属度
            [outputMF, outputMFType] = calcOutputMF(y(i, :), d, alpha, theta, gamma, epsilon);
            
            % 计算规则的置信度
            ruleConfidence = calcRuleConfidence(inputMF, inputMFType, outputMF, outputMFType);
            
            % 更新权重
            [w, d, alpha, theta, gamma, epsilon] = updateWeights(w, d, alpha, theta, gamma, epsilon, inputMF, inputMFType, outputMF, outputMFType, y(i, :), ruleConfidence, lr);
            
            % 计算误差
            output = evalT2SONFS(T2SONFS, x(i, :));
            error(i) = norm(y(i, :) - output);
        end
        
        % 计算MSE
        mse(epoch) = sum(error.^2) / m;
    end
    
    % 更新T2SONFS的参数和权重
    T2SONFS.W = w;
    T2SONFS.D = d;
    T2SONFS.Alpha = alpha;
    T2SONFS.Theta = theta;
    T2SONFS.Gamma = gamma;
    T2SONFS.Epsilon = epsilon;
end
