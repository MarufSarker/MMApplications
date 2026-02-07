/*
 * MMApplications
 * Copyright (C) 2026  Maruf Sarker
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */


package mm.android.applications;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.widget.Toast;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;


public class BookmarksAdd extends Activity
{
    private static native boolean jniInsertBookmark(String title, String url);


    private void logTxt(String string)
    {
        Log.d("BookmarksAdd", string);
        Toast.makeText(BookmarksAdd.this, string, Toast.LENGTH_LONG).show();
    }


    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        Intent intent = getIntent();

        try
        {
            processIntent(intent);
        }
        catch (Exception e)
        {
            e.printStackTrace();
            System.out.println(e);
            logTxt(e.toString());
        }

        new Handler(Looper.getMainLooper()).postDelayed(new Runnable() {
            @Override
            public void run() {
                BookmarksAdd.this.finish();
            }
        }, 2000);
    }


    private void processIntent(Intent intent)
    {
        if (intent == null || !Intent.ACTION_SEND.equals(intent.getAction()))
        {
            logTxt("Invalid Intent");
            return;
        }

        String extraText = intent.hasExtra(Intent.EXTRA_TEXT) ?
            intent.getStringExtra(Intent.EXTRA_TEXT) : null;
        String extraSubject = intent.hasExtra(Intent.EXTRA_SUBJECT) ?
            intent.getStringExtra(Intent.EXTRA_SUBJECT) : null;

        if (extraText == null)
        {
            logTxt("Invalid URLs");
            return;
        }
        if (extraSubject == null)
        {
            logTxt("Invalid Titles");
            return;
        }

        List<String> tmpUrls = new ArrayList<String>(
                                Arrays.asList(extraText.split("\n")));
        ArrayList<String> urls = new ArrayList<>();

        for (String v : tmpUrls)
        {
            if (v == null)
                continue;
            String _v = v.strip();
            if (_v.length() <= 0)
                continue;
            urls.add(_v);
        }

        if (urls.size() <= 0)
        {
            logTxt("No URL Found");
            return;
        }

        List<String> titles = new ArrayList<String>(Arrays.asList(
                            extraSubject.split(", ", urls.size())));

        int added = 0;
        int failed = 0;

        for (int i = 0; i < urls.size(); ++i)
        {
            String url = urls.get(i);
            String title = "";

            if (i < titles.size())
                title = titles.get(i);

            boolean res = jniInsertBookmark(title, url);
            String isAdded = res ? "Added" : "Failed Adding";

            logTxt(isAdded + ": " + title + " [" + url + "]");

            if (res)
                added += 1;
            else
                failed += 1;
        }
    }
}
