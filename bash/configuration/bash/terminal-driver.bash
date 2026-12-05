if [ -t 0 ]
then
    # Use the default bytes for everything except kill and eof.
    # The others need to be bound in the kitty configuration.
    stty \
        intr '^C' \
        quit "^\\" \
        eof '^E' \
        erase '^?' \
        werase '^W' \
        kill '^H' \
        start undef \
        stop undef \
        susp undef \
        rprnt undef \
        lnext undef \
        discard undef \
        -ixon
fi
