% MATLAB code for a Type-2 Self-Organizing Neural Fuzzy System 

% Initialize parameters
numInputs = 2;
numMFs = 3;
numRules = 9;
learningRate = 0.1;
epoch = 1000;
errorTolerance = 1e-6;
range = [-5 5];

% Generate initial fuzzy sets
mfType = 'gbellmf';
for i = 1:numInputs
    for j = 1:numMFs
        mfParams{i}{j} = [(range(2)-range(1))/(numMFs-1)*(j-1)+range(1),...
            (range(2)-range(1))/(numMFs-1), 1];
    end
end

% Generate initial rule base
ruleList = zeros(numRules,numInputs+1);
for i = 1:numRules
    for j = 1:numInputs
        ruleList(i,j) = ceil(rand*numMFs);
    end
    ruleList(i,end) = rand;
end

% Generate training data
numData = 100;
X = range(1)+(range(2)-range(1))*rand(numData,numInputs);
Y = sin(X(:,1)).*cos(X(:,2));

% Train TS-SONFS
error = Inf;
for i = 1:epoch
    oldError = error;
    error = 0;
    for j = 1:numData
        % Compute firing strengths
        fs = zeros(numRules,1);
        for k = 1:numRules
            fs(k) = min([gauss2mf(X(j,1),mfParams{1}{ruleList(k,1)}) ...
                gauss2mf(X(j,2),mfParams{2}{ruleList(k,2)})]);
        end
        
        % Compute output
        numerator = 0;
        denominator = 0;
        for k = 1:numRules
            numerator = numerator + ruleList(k,end)*fs(k)*Y(j);
            denominator = denominator + ruleList(k,end)*fs(k);
        end
        Yhat(j) = numerator/denominator;
        
        % Compute error
        error = error + (Yhat(j)-Y(j))^2;
        
        % Update rule weights
        for k = 1:numRules
            if fs(k) > 0
                ruleList(k,end) = ruleList(k,end) + learningRate*fs(k)*...
                    (Y(j)-Yhat(j))*denominator;
            end
        end
        
        % Update fuzzy sets
        for k = 1:numInputs
            for l = 1:numMFs
                mfParams{k}{l}(1) = mfParams{k}{l}(1) - learningRate*...
                    sum(fs.*(Y-Yhat).*ruleList(:,k).*...
                    gauss2mf(X(:,k),mfParams{k}{l}))/sum(fs);
                mfParams{k}{l}(3) = max(mfParams{k}{l}(3) - learningRate*...
                    sum(fs.*(Y-Yhat).*ruleList(:,k).*...
                    (X(:,k)-mfParams{k}{l}(1)).*...
                    gauss2mf(X(:,k),mfParams{k}{l}))/sum(fs),0.1);
            end
        end
    end
    if abs(oldError-error) < errorTolerance
        break;
    end
end

% Test TS-SONFS
Xtest = range(1)+(range(2)-range(1))
