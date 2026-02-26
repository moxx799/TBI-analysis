function display_ML(ML,centroids)
x_coords=centroids(1,:);
y_coords=centroids(2,:);
scatter(x_coords,y_coords,'black');
if ~isempty(ML)
    hold on;
    for i=randi([1, length(ML)],100)
        ids=cell2mat(ML(i));
        plot([x_coords(ids(1)),x_coords(ids(2))],[y_coords(ids(1)),y_coords(ids(2))],'Linewidth',8);
        hold on;
    end
end
end
