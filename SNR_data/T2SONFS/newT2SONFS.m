function net = newT2SONFS(varargin)
%newT2SONFS Create a new type-2 self-organizing neural fuzzy system
%   newT2SONFS() creates a new type-2 self-organizing neural fuzzy system
%   with default parameters.
%
%   newT2SONFS(name1, value1, name2, value2, ...) creates a new type-2
%   self-organizing neural fuzzy system with the specified property
%   values. Valid property names are:
%
%      Name               Description
%      'NumDimensions'    The number of input dimensions
%      'NumMFs'           The number of membership functions per dimension
%      'InputRange'       The range of input values [min max]
%      'OutputRange'      The range of output values [min max]
%      'T2Fuzziness'      The fuzziness parameter for type-2 fuzzy sets
%      'LearningRate'     The learning rate for the system
%      'ForgettingFactor' The forgetting factor for the system
%      'RuleAggregation'  The rule aggregation method ('wA' or 'wB')
%
%   Example:
%
%      % Create a new T2SONFS with two input dimensions, three MFs per
%      % dimension, and input and output ranges of [-1 1]
%      net = newT2SONFS('NumDimensions', 2, 'NumMFs', 3, ...
%                       'InputRange', [-1 1], 'OutputRange', [-1 1]);
%
%   See also trainT2SONFS, evalT2SONFS.

% Parse inputs
options = parseInputs(varargin);

% Initialize network
net.Name = '';
net.NumDimensions = options.NumDimensions;
net.NumMFs = options.NumMFs;
net.InputRange = options.InputRange;
net.OutputRange = options.OutputRange;
net.T2Fuzziness = options.T2Fuzziness;
net.LearningRate = options.LearningRate;
net.ForgettingFactor = options.ForgettingFactor;
net.RuleAggregation = options.RuleAggregation;
net.Rules = [];
net.Centers = cell(net.NumDimensions, net.NumMFs);
net.Radii = cell(net.NumDimensions, net.NumMFs);
net.InputMFs = cell(net.NumDimensions, net.NumMFs);
net.OutputMFs = cell(net.NumMFs^net.NumDimensions, 1);
net.OutputMFsWeights = [];
net.OutputMFsWeightsPrev = [];
net.NumRules = 0;

end

function options = parseInputs(args)
%parseInputs Parse input arguments and return options structure

% Default values
options.NumDimensions = 1;
options.NumMFs = 2;
options.InputRange = [-1 1];
options.OutputRange = [-1 1];
options.T2Fuzziness = 0.8;
options.LearningRate = 0.1;
options.ForgettingFactor = 0.95;
options.RuleAggregation = 'wA';

% Check for extra arguments
if mod(length(args), 2) ~= 0
    error('Uneven number of input arguments.');
end

% Parse input arguments
for i = 1:2:length(args)
    name = args{i};
    value = args{i+1};
    switch name
        case 'NumDimensions'
            validateattributes(value, {'numeric'}, ...
                {'scalar', 'integer', 'positive'});
            options.NumDimensions = value;
        case 'NumMFs'
            validateattributes(value, {'numeric'}, ...
               
