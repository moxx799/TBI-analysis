function [X1_norm, X2_norm] = normalizationfcn(X1,X2,type)

switch type
    case 1
        X1_norm = X1 - repmat(mean(X1,2),1,size(X1,2));
        X2_norm = X2 - repmat(mean(X1,2),1,size(X2,2));
    case 2
        X11 = X1 - repmat(mean(X1,2),1,size(X1,2));
        X1_norm = X11./(repmat(std(X11,0,2),1,size(X11,2)));
        X21 = X2 - repmat(mean(X1,2),1,size(X2,2));
        X2_norm = X21./(repmat(std(X11,0,2),1,size(X21,2)));
    case 3
        X11 = X1 - repmat(min(X1,[],2),1,size(X1,2));
        X1_norm = X11./...
            (repmat(max(X1,[],2),1,size(X1,2))-...
            repmat(min(X1,[],2),1,size(X1,2)));
        X21 = X2 - repmat(min(X1,[],2),1,size(X2,2));
        X2_norm = X21./...
            (repmat(max(X1,[],2),1,size(X2,2))-...
            repmat(min(X1,[],2),1,size(X2,2)));
    case 4
        X1_norm = X1/max(X1(:));
        X2_norm  = X2/max(X1(:));
end




