function display_ML3(ML,centroids)
x_coords=centroids(1,:);
y_coords=centroids(2,:);
scatter(x_coords,y_coords,'black');
colors=['r','g','b','y','c','m'];
if ~isempty(ML)
    hold on;
    for i=1:length(ML)
        ids=cell2mat(ML(i));
        scatter(x_coords(ids),y_coords(ids),5,colors(i),'filled');
        hold on;
    end
end
end
