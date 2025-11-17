function ruleStrengths = evalRuleStrengths(inputMFValues, RuleParams)
%用于计算规则强度
%在上述代码中，首先提取规则的前提和结论MF的隶属度值，然后使用calcRuleConfidence函数计算规则强度。
%最后，将所有规则的强度存储在一个数组中。
    numRules = size(RuleParams, 1);
    ruleStrengths = zeros(1, numRules);
    
    for i = 1:numRules
        antecedentMFValues = inputMFValues(RuleParams(i).antecedents);
        ruleStrengths(i) = calcRuleConfidence(antecedentMFValues, RuleParams(i).antecedentOp, RuleParams(i).consequentMF);
    end
    
end
