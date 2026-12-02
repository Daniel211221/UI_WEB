import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.text.Normalizer;
import java.util.*;
import java.util.regex.*;

/** Temporary differential harness mirroring SentimentService's V2 scoring loop. */
public class JavaSentimentV2Reference {
    static final Pattern URL = Pattern.compile("https?://\\S+|www\\.\\S+", Pattern.CASE_INSENSITIVE);
    static final Pattern HTML = Pattern.compile("<[^>]+>");
    static final Pattern POS = Pattern.compile("[😍🥰😊😁👍❤💯👌]");
    static final Pattern NEG = Pattern.compile("[😡🤬😞😢😭👎💔]");
    static final Pattern WORD = Pattern.compile("(?U)\\b\\w+\\b");
    static final Pattern REPEAT = Pattern.compile("(\\p{L})\\1{2,}", Pattern.UNICODE_CASE);
    static final Map<String,String> ALIAS = Map.ofEntries(
        Map.entry("k","không"), Map.entry("ko","không"), Map.entry("khum","không"),
        Map.entry("hok","không"), Map.entry("hong","không"), Map.entry("hông","không"),
        Map.entry("sp","sảnphẩm"), Map.entry("đt","điệnthoại"), Map.entry("dt","điệnthoại"),
        Map.entry("nv","nhânviên"), Map.entry("bh","bảohành"), Map.entry("oke","ok"),
        Map.entry("oki","ok"), Map.entry("dc","được"), Map.entry("đc","được"),
        Map.entry("bthg","bìnhthường"), Map.entry("mik","mình"), Map.entry("mn","mọingười"),
        Map.entry("cx","cũng"), Map.entry("thik","thích"), Map.entry("thx","cảmơn"),
        Map.entry("thanks","cảmơn"), Map.entry("tks","cảmơn"), Map.entry("thui","thôi")
    );
    String[] classes;
    Map<String,Integer> vocab = new HashMap<>();
    double[] idf;
    double[][] weights;
    double[] intercept, offsets;
    int ngramMax;

    JavaSentimentV2Reference(Path dir) throws Exception {
        Properties p = new Properties();
        try (Reader r = Files.newBufferedReader(dir.resolve("meta.properties"), StandardCharsets.UTF_8)) { p.load(r); }
        classes = p.getProperty("classes").split(",");
        ngramMax = Integer.parseInt(p.getProperty("wordNgramMax"));
        intercept = parseDoubles(p.getProperty("intercept"));
        offsets = parseDoubles(p.getProperty("offsets"));
        int size = Integer.parseInt(p.getProperty("vocabSize"));
        String[] terms = new String[size];
        try (BufferedReader br = Files.newBufferedReader(dir.resolve("vocab.tsv"), StandardCharsets.UTF_8)) {
            String line;
            while ((line=br.readLine())!=null) {
                int tab=line.indexOf('\t');
                int idx=Integer.parseInt(line.substring(0,tab));
                String term=line.substring(tab+1);
                terms[idx]=term; vocab.put(term,idx);
            }
        }
        idf=readDoubles(dir.resolve("idf.bin"),size);
        weights=new double[3][];
        try (DataInputStream in=new DataInputStream(new BufferedInputStream(Files.newInputStream(dir.resolve("weights.bin"))))) {
            for (int c=0;c<3;c++) { weights[c]=new double[size]; for(int i=0;i<size;i++) weights[c][i]=in.readDouble(); }
        }
    }
    static double[] parseDoubles(String s) { String[] p=s.split(","); double[] a=new double[p.length]; for(int i=0;i<p.length;i++)a[i]=Double.parseDouble(p[i]); return a; }
    static double[] readDoubles(Path p,int n)throws Exception { double[] a=new double[n]; try(DataInputStream in=new DataInputStream(new BufferedInputStream(Files.newInputStream(p)))) { for(int i=0;i<n;i++)a[i]=in.readDouble(); } return a; }
    List<String> tokenize(String raw) {
        String norm=Normalizer.normalize(raw,Normalizer.Form.NFKC).toLowerCase(Locale.ROOT);
        norm=URL.matcher(norm).replaceAll(" url "); norm=HTML.matcher(norm).replaceAll(" ");
        norm=POS.matcher(norm).replaceAll(" emopos "); norm=NEG.matcher(norm).replaceAll(" emoneg ");
        List<String> out=new ArrayList<>(); Matcher m=WORD.matcher(norm);
        while(m.find()) { String t=REPEAT.matcher(m.group()).replaceAll("$1$1"); out.add(ALIAS.getOrDefault(t,t)); }
        return out;
    }
    String predict(String text) {
        List<String> tokens=tokenize(text);
        TreeMap<Integer,Integer> tf=new TreeMap<>();
        for(int i=0;i<tokens.size();i++) {
            add("w:"+tokens.get(i),tf);
            if(i>0)add("w:"+tokens.get(i-1)+" "+tokens.get(i),tf);
            if(i>1 && ngramMax>=3)add("w:"+tokens.get(i-2)+" "+tokens.get(i-1)+" "+tokens.get(i),tf);
        }
        if(tf.isEmpty())return "NONE\t0";
        TreeMap<Integer,Double> vec=new TreeMap<>(); double normSq=0;
        for(var e:tf.entrySet()) { int idx=e.getKey(); double v=idf[idx]; vec.put(idx,v); normSq+=v*v; }
        double norm=Math.sqrt(normSq); if(norm==0)return "NONE\t0";
        double[] scores=new double[3];
        for(int c=0;c<3;c++) { double score=intercept[c]; for(var e:vec.entrySet()) score+=weights[c][e.getKey()]*(e.getValue()/norm); score+=offsets[c]; scores[c]=score; }
        int best=0,second=1;
        if(scores[second]>scores[best]) { int t=best;best=second;second=t; }
        for(int i=2;i<scores.length;i++) { if(scores[i]>scores[best]) {second=best;best=i;} else if(scores[i]>scores[second])second=i; }
        return classes[best]+"\t"+Double.toString(scores[best]-scores[second]);
    }
    void add(String term,Map<Integer,Integer> tf) { Integer i=vocab.get(term); if(i!=null)tf.merge(i,1,Integer::sum); }
    public static void main(String[] args)throws Exception {
        JavaSentimentV2Reference m=new JavaSentimentV2Reference(Path.of(args[0]));
        try(BufferedReader br=Files.newBufferedReader(Path.of(args[1]),StandardCharsets.UTF_8)) {
            String line; while((line=br.readLine())!=null) {
                String text=new String(Base64.getDecoder().decode(line),StandardCharsets.UTF_8);
                System.out.println(m.predict(text));
            }
        }
    }
}
