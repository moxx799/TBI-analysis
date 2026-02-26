function [pos,neg] = detection_counts(call,ids,pos_mask,neg_mask)

    pos=0;
    neg=0;

    for j=1:size(ids,1)
        cx=call(1,ids(j));
        cy=call(2,ids(j));
        if pos_mask(cy,cx)>0
            pos=pos+1;
        else
            if neg_mask(cy,cx)>0
                neg=neg+1;
            end
        end
    end
         
end

