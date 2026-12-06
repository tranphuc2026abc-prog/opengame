package vn.edu.pks.minigames;

import android.os.Bundle;
import android.view.WindowInsets;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.LinearLayout;
import androidx.activity.ComponentActivity;
import androidx.activity.OnBackPressedCallback;
import androidx.webkit.WebViewAssetLoader;

public final class MainActivity extends ComponentActivity {
    private static final String HOST = "appassets.androidplatform.net";
    private static final String HOME = "https://" + HOST + "/assets/index.html";
    private WebView gameView;
    private final OnBackPressedCallback backToCatalog = new OnBackPressedCallback(true) {
        @Override public void handleOnBackPressed() {
            if (HOME.equals(gameView.getUrl())) {
                setEnabled(false);
                getOnBackPressedDispatcher().onBackPressed();
            } else {
                gameView.loadUrl(HOME);
            }
        }
    };

    @Override
    public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setBackgroundDrawableResource(android.R.color.black);
        gameView = new WebView(this);
        gameView.setBackgroundColor(0xff152b2d);
        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        layout.setBackgroundColor(0xff152b2d);
        Button catalogButton = new Button(this);
        catalogButton.setText("Kho game");
        catalogButton.setAllCaps(false);
        catalogButton.setOnClickListener(view -> {
            if (!HOME.equals(gameView.getUrl())) gameView.loadUrl(HOME);
        });
        layout.addView(catalogButton, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT));
        layout.addView(gameView, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, 0, 1));
        layout.setOnApplyWindowInsetsListener((view, insets) -> {
            if (android.os.Build.VERSION.SDK_INT >= 30) {
                android.graphics.Insets edges = insets.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());
                view.setPadding(edges.left, edges.top, edges.right, edges.bottom);
            }
            return insets;
        });
        WebViewAssetLoader assets = new WebViewAssetLoader.Builder()
            .addPathHandler("/assets/", new WebViewAssetLoader.AssetsPathHandler(this))
            .build();
        gameView.getSettings().setJavaScriptEnabled(true);
        gameView.getSettings().setDomStorageEnabled(true);
        gameView.getSettings().setAllowFileAccess(false);
        gameView.getSettings().setAllowContentAccess(false);
        gameView.getSettings().setBlockNetworkLoads(true);
        getOnBackPressedDispatcher().addCallback(this, backToCatalog);
        gameView.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                return !"https".equals(request.getUrl().getScheme()) || !HOST.equals(request.getUrl().getHost());
            }

            @Override
            public WebResourceResponse shouldInterceptRequest(WebView view, WebResourceRequest request) {
                return assets.shouldInterceptRequest(request.getUrl());
            }
        });
        setContentView(layout);
        if (state == null || gameView.restoreState(state) == null) gameView.loadUrl(HOME);
    }

    @Override
    protected void onSaveInstanceState(Bundle state) {
        gameView.saveState(state);
        super.onSaveInstanceState(state);
    }

}
