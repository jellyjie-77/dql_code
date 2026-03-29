function [F1Weights, F2Weights] = updateWeights(F1Weights, F2Weights, RuleParams, eta, alpha)
%在上述代码中，首先提取规则的前提和结论MF的隶属度值。然后，使用前提MF和结论MF的隶属度值更新F1层和F2层的权重参数。
%其中，eta是学习率，alpha是正则化参数。
    % extract rule antecedent and consequent parameters
    antecedentMFValues = RuleParams.antecedentMFValues;
    consequentMFValues = RuleParams.consequentMFValues;
    
    % update F1 weights
    for i = 1:length(antecedentMFValues)
        F1Weights(i, :) = F1Weights(i, :) + eta*antecedentMFValues(i)*(consequentMFValues - F2Weights)*F2Weights' + alpha*(F1Weights(i, :) - F1Weights(i, :).^2);
    end
    
    % update F2 weights
    F2Weights = F2Weights + eta*consequentMFValues'*(antecedentMFValues - F1Weights) + alpha*(F2Weights - F2Weights.^2);
end
