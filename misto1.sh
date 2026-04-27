#!/bin/bash
# Scenario misto: client WiFi, server Ethernet
# Modifica SERVER con l'IP del tuo server

SERVER="192.168.1.81"   # <-- cambia con il tuo IP
PORT=5201
REPS=5
DURATION=10
OUTDIR="./risultati_misto"
CSV="$OUTDIR/risultati.csv"
INTERFACE=eth0
mkdir -p "$OUTDIR"
echo "proto,direzione,rep,mbps,loss" > "$CSV"
# Converte qualsiasi valore iperf3 in Mbps
to_mbps() {
    local val="$1"
    local unit="$2"
    case "$unit" in
        Gbits/sec) echo "$val * 1000" | bc ;;
        Mbits/sec) echo "$val" ;;
        Kbits/sec) echo "scale=4; $val / 1000" | bc ;;
        *) echo "0" ;;
    esac
}

stats() {
    local arr=("$@")
    printf '%s\n' "${arr[@]}" | awk '
    BEGIN { min=9999999; max=0; sum=0; n=0 }
    { v=$1+0; if(v==0) next; sum+=v; n++; if(v<min)min=v; if(v>max)max=v; a[n]=v }
    END {
        if(n==0) { print "  Nessun dato valido"; exit }
        avg=sum/n
        s=0; for(i=1;i<=n;i++) s+=(a[i]-avg)^2
        printf "  Media: %.2f Mbps | Min: %.2f | Max: %.2f | StdDev: %.3f\n", avg, min, max, sqrt(s/n)
    }'
}

echo "=== SCENARIO MISTO - client WiFi, server Ethernet ==="

# ---- TCP ----
for DIR in TX RX; do
    echo ""
    echo "--- TCP $DIR ---"
    VALUES=()
    echo "mettere password per cambiare mtu"
    sudo ip link set $INTERFACE  mtu 9000

    for i in $(seq 1 $REPS); do
        FLAGS=""
        [[ "$DIR" == "RX" ]] && FLAGS="-R"

        RAW=$(iperf3 -c "$SERVER" -p "$PORT" -t "$DURATION" $FLAGS 2>&1)

        # Goodput = dati ricevuti dall'altro capo
        if [[ "$DIR" == "TX" ]]; then
            LINE=$(echo "$RAW" | grep "receiver" | tail -1)
            VAL=$(echo "$LINE"  | awk '{print $(NF-2)}')
            UNIT=$(echo "$LINE" | awk '{print $(NF-1)}')
        else
            LINE=$(echo "$RAW" | grep "sender" | tail -1)
            VAL=$(echo "$LINE"  | awk '{print $(NF-3)}')
            UNIT=$(echo "$LINE" | awk '{print $(NF-2)}')
        fi

        
        MBPS=$(to_mbps "$VAL" "$UNIT")

        echo "  Rep $i: $MBPS Mbps  ($VAL $UNIT)"
        VALUES+=("$MBPS")
        echo "tcp,$DIR,$i,$MBPS," >> "$CSV"
        sleep 1
    done
	
    stats "${VALUES[@]}"
done
echo "mettere password per cambiare mtu "
sudo ip link set $INTERFACE mtu 1500
# ---- UDP ----
for DIR in TX RX; do
    echo ""
    echo "--- UDP $DIR ---"
    VALUES=()

    for i in $(seq 1 $REPS); do
        FLAGS="-u -b 100M -l 1472"
        [[ "$DIR" == "RX" ]] && FLAGS="$FLAGS -R"

        RAW=$(iperf3 -c "$SERVER" -p "$PORT" -t "$DURATION" $FLAGS2>&1)

        # Per UDP il goodput reale e' quello del receiver (pacchetti effettivamente arrivati)
        LINE=$(echo "$RAW" | grep "receiver" | tail -1)

        VAL=$(echo "$LINE"  | awk '{print $(NF-6)}')
        UNIT=$(echo "$LINE" | awk '{print $(NF-5)}')
        MBPS=$(to_mbps "$VAL" "$UNIT")

        # Pacchetti persi (formato iperf3: "X/Y (Z%)")
        LOST=$(echo "$LINE" | grep -oP '\(\K[^)]+%[^)]*\)')
        [[ -z "$LOST" ]] && LOST="n/d"

        echo "  Rep $i: $MBPS Mbps  ($VAL $UNIT) | loss: $LOST"
        VALUES+=("$MBPS")
        echo "udp,$DIR,$i,$MBPS,$LOST" >> "$CSV"
        sleep 1
    done

    stats "${VALUES[@]}"
done
