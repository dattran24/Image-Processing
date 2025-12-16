function simpsampling(f,x,n)
    L=zeros(n,n);
    L0=x;
    I=eye(n);
    for i=1:n
        L(:,i)=randn(n,1)-L0;
    end
    deltaf=zeros(n,1);
    for i=1:n
        deltaf(i)=f(L(:,i))-f(L0);
    end

end