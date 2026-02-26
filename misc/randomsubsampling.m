function data1 = randomsubsampling(data,type,train_num,test_num,train_percent,test_percent)

if nargin < 3
    error('Not enough input arguments.');
end
if nargin < 4
    test_num = [];
end
if nargin < 5
    train_percent = [];
end

X = data.X;
y = data.y;

cls_lab    = unique(y);
cls_num    = length(cls_lab);
n          = size(X,2);
rand_order = randperm(n);
X_rand     = X(:,rand_order);
y_rand     = y(rand_order);

switch type
    case '1'
        y1_ind = []; y2_ind = [];
        for i = 1 : cls_num
            tmp_ind = find(y_rand==cls_lab(i));
            tmp_ind = tmp_ind(:);
            y1_ind = [y1_ind; tmp_ind(1:train_num)];
            y2_ind = [y2_ind; tmp_ind(train_num+1:end)];
        end
        X1 = X_rand(:,y1_ind); y1 = y_rand(y1_ind);
        X2 = X_rand(:,y2_ind); y2 = y_rand(y2_ind);         
    case '2'
        y1_ind = []; y2_ind = [];
        for i = 1 : cls_num
            tmp_lab = find(y_rand==cls_lab(i));
            tmp_lab = tmp_lab(:);
            y1_ind = [y1_ind; tmp_lab(1:train_num)];
            y2_ind = [y2_ind; tmp_lab(train_num+1:train_num+test_num)];
        end
        X1 = X_rand(:,y1_ind); y1 = y_rand(y1_ind); 
        X2 = X_rand(:,y2_ind); y2 = y_rand(y2_ind);
    case '3'
        y1 = []; y2 = [];
        for i = 1 : cls_num
            tmp_lab = find(y_rand==cls_lab(i));
            train_num = round(train_percent * length(tmp_lab));
            y1 = [y1, tmp_lab(1:train_num)];
            y2 = [y2, tmp_lab(train_num+1:end)];
        end
        ind1 = sort(y1); ind2 = sort(y2);
        X1 = X_rand(:,ind1); X2 = X_rand(:,ind2);
        y1 = y_rand(ind1); y2 = y_rand(ind2);
    case '4'
        y1_ind = []; y2_ind = [];
        for i = 1 : cls_num
            tmp_lab = find(y_rand==cls_lab(i));
            train_num = round(train_percent * length(tmp_lab));
            test_num = round(test_percent * length(tmp_lab));
            y1_ind = [y1_ind, tmp_lab(1:train_num)];
            y2_ind = [y2_ind, tmp_lab(train_num+1:train_num+test_num)];
        end
%         y1_ind = sort(y1_ind); y2_ind = sort(y2_ind);
        X1 = X_rand(:,y1_ind); X2 = X_rand(:,y2_ind);
        y1 = y_rand(y1_ind); y2 = y_rand(y2_ind);
end

y1 = y1(:);
y2 = y2(:);
data1.X1 = X1;
data1.X2 = X2;
data1.y1 = y1;
data1.y2 = y2;



