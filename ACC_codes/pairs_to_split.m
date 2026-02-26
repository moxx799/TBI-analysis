function pairs_lbl = pairs_to_split(sco,preds,features,ML,CL,selected_ids,Q)
 Qby2=floor(Q/2);
%get pairs from each cluster to be split 
%ML on full
 pairs_lbl=[];

for j=1:numel(selected_ids)
    cnt_x=0;
    out=cell2mat(selected_ids(j));
    scores=cell2mat(sco(j));
    pairs=nchoosek(1:length(out),2);
    % for all pairs, get eligible pairs
    for i=1:size(pairs,1)
        x=out(pairs(i,1));
        y=out(pairs(i,2));
        ml_a_x=0;
        cl_a_x=0;
        ml_a_y=0;
        cl_a_y=0;
        if ismember(x,[ML{:}])%isKey(ML_map,num2str(cluster_ids(j)))
            k=1;
            while (ml_a_x==0 || k<numel(ML)) 
                if ismember(x,ML{k})
                    ml_a_x=length(ML{k})-1;
                end
                k=k+1;
            end
        end
        if ismember(y,[ML{:}])%isKey(ML_map,num2str(cluster_ids(j)))
            k=1;
            while (ml_a_y==0 || k<numel(ML)) 
                if ismember(y,ML{k})
                    ml_a_y=length(ML{k})-1;
                end
                k=k+1;
            end
        end
        if ismember(x,[CL{:}])%isKey(ML_map,num2str(cluster_ids(j)))
            k=1;
            while (cl_a_x==0 || k<numel(CL)) 
                if ismember(x,CL{k})
                    cl_a_x=length(CL{k})-1;
                end
                k=k+1;
            end
        end
        if ismember(y,[CL{:}])%isKey(ML_map,num2str(cluster_ids(j)))
            k=1;
            while (cl_a_y==0 || k<numel(CL)) 
                if ismember(y,CL{k})
                    cl_a_y=length(CL{k})-1;
                end
                k=k+1;
            end
        end
       if preds(x)==preds(y)
        %consider for X
            val=sum((features(:,x)-features(:,y)).^2)*(1+scores(pairs(i,1)))*(1+scores(pairs(i,2)))/((1+ml_a_x+cl_a_x)*(1+ml_a_y+cl_a_y));
            cnt_x=cnt_x+1;
            val_X(cnt_x)=val;
            pair_X(cnt_x,:)=[x,y];
       end
    end
    %for each cluster find pairs which have same label, but might need
    %relabeling
    if ~isempty(val_X)
        [~,val_ids_X]=sort(val_X);
        %make sure unique picks
        num_X=0;
        visited_X=[];
        ids_X=[];
        %half highest and half lowest
        k_X=1;
        while num_X<Qby2 && k_X<=length(val_X)
            id_x=val_ids_X(length(val_X)-k_X+1);
            if isempty(visited_X)
                ids_X=[ids_X;id_x];
                visited_X=[visited_X,pair_X(id_x,:)];
                num_X=num_X+1; 
            else
                if ~(any(ismember(visited_X,pair_X(id_x,1))) || any(ismember(visited_X,pair_X(id_x,2))))
                    ids_X=[ids_X;id_x];
                    visited_X=[visited_X,pair_X(id_x,:)];
                    num_X=num_X+1; 
                end
            end
            k_X=k_X+1;
        end
        
        while num_X<Q && k_X<=length(val_X)
            id_x=k_X;
            if isempty(visited_X)
                ids_X=[ids_X;id_x];
                visited_X=[visited_X,pair_X(id_x,:)];
                num_X=num_X+1; 
            else
                if ~(any(ismember(visited_X,pair_X(id_x,1))) || any(ismember(visited_X,pair_X(id_x,2))))
                    ids_X=[ids_X;id_x];
                    visited_X=[visited_X,pair_X(id_x,:)];
                    num_X=num_X+1; 
                end
            end
            k_X=k_X+1;
        end
        pairs_X=pair_X(ids_X,:);
        pairs_lbl=[pairs_lbl;pairs_X];
        clear pair_X
        clear val_X
    end
end

end



