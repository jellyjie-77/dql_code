function output = evalT2SONFS(T2SONFS, input)
%在上述代码中，首先使用evalInputMFs函数计算输入MF度量值，然后使用evalRuleStrengths函数评估规则强度，
%使用evalOutputMFs函数计算输出MF度量值，然后使用归一化规则强度进行输出模糊化，
%最后使用evalOutputDefuzzification函数进行输出反模糊化，得到最终的输出值。
    % 输入MF度量
    inputMFValues = evalInputMFs(T2SONFS, input);
    
    % 规则评估
    ruleStrengths = evalRuleStrengths(T2SONFS, inputMFValues);
    
    % 归一化规则强度
    normStrengths = ruleStrengths ./ sum(ruleStrengths);
    
    % 输出MF度量
    outputMFValues = evalOutputMFs(T2SONFS, input, inputMFValues);
    
    % 输出模糊化
    outputFuzzification = sum(bsxfun(@times, normStrengths', outputMFValues), 1);
    
    % 输出反模糊化
    output = evalOutputDefuzzification(T2SONFS, outputFuzzification);
end
