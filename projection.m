function z = projection(gamma,x)
    z = sign(x).*min(abs(x),gamma);
end