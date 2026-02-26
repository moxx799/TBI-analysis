function data1 = randomsubsampling_brain(data,train_frac)

if nargin < 2
    error('Not enough input arguments.');
end


X = data.features;
ce= data.centroids;

n          = size(X,2);
rand_order = randperm(n);
X_rand     = X(:,rand_order);
ce_rand = ce(:,rand_order);

%insert metrics for good randomsubsampling
train_num = round(train_frac * n);

data1.features1 = X_rand(:,1:train_num);
data1.features2 = X_rand(:,1+train_num:end);
data1.centroids1 =ce_rand(:,1:train_num);
data1.centroids2 =ce_rand(:,1+train_num:end);
data1.ind1=rand_order(1:train_num);
data1.ind2=rand_order(1+train_num:end);



