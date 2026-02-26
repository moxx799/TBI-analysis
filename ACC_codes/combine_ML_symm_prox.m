function ML = combine_ML_symm_prox(ML_symm,ML_prox)

j=1;
i_done=[];
for i=1:numel(ML_symm)
    if isempty(i_done)
        run=1;
    else
        if ~ismember(i_done,i)
            run=1;
        else
            run=0;
        end
    end
    matching_ids=[];
    pairs_symm_match=[];
    pairs_prox_match=[];
    if run==1
        pairs_symm=cell2mat(ML_symm(i));
        pairs_prox=cell2mat(ML_prox(i));
        ids=setdiff(1:numel(ML_symm),i);
        %if any match
        if any(ismember(ids,[ML_prox{ids}]))
            %find where is the match and combine them
            for k=1:length(ids)
               if any(ismember(pairs_symm,[ML_prox{k}]))
                   matching_ids=[matching_ids;k];
                   pairs_symm_match=[pairs_symm_match;cell2mat(ML_symm(k))];
                   pairs_prox_match=[pairs_prox_match;cell2mat(ML_prox(k))];              
               end
            end
            i_done=[i_done;matching_ids]; %make sure, it doesn't come up again
            %i should be connected to all in matching_ids
        end
        %check if any pair has overlaps
        ML{j}=horzcat(pairs_symm,pairs_prox,pairs_symm_match,pairs_prox_match);
        i_done=[i_done;i];
        j=j+1;
    end
 end

end

