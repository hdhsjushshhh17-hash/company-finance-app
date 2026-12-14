package com.company.finance;

import android.app.Activity;
import android.os.Bundle;
import android.widget.*;
import android.view.View;
import android.view.ViewGroup;
import android.content.*;
import android.database.sqlite.*;
import android.database.*;
import android.text.*;
import android.graphics.*;

public class Main extends Activity {
    private SQLiteDatabase db;
    private LinearLayout mainLayout;
    private ScrollView scrollView;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        db = openOrCreateDatabase("company_finance.db", MODE_PRIVATE, null);
        db.execSQL("CREATE TABLE IF NOT EXISTS transactions (id INTEGER PRIMARY KEY AUTOINCREMENT, type TEXT, category TEXT, description TEXT, amount REAL, date TEXT)");
        db.execSQL("CREATE TABLE IF NOT EXISTS employees (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, role TEXT, base_salary REAL, bonus REAL, deduction REAL, is_paid INTEGER DEFAULT 0)");

        scrollView = new ScrollView(this);
        mainLayout = new LinearLayout(this);
        mainLayout.setOrientation(LinearLayout.VERTICAL);
        mainLayout.setPadding(20, 20, 20, 20);
        scrollView.addView(mainLayout);
        setContentView(scrollView);

        TextView header = new TextView(this);
        header.setText("إدارة الأرباح والرواتب");
        header.setTextSize(24);
        header.setTypeface(null, Typeface.BOLD);
        header.setGravity(Gravity.CENTER);
        header.setPadding(0, 0, 0, 20);
        mainLayout.addView(header);

        addSection("المعاملات المالية");
        addButton("إضافة إيراد", v -> showTransactionDialog("income"));
        addButton("إضافة مصروف", v -> showTransactionDialog("expense"));

        addSection("إدارة الموظفين");
        addButton("إضافة موظف", v -> showEmployeeDialog());
        addButton("عرض الموظفين", v -> showEmployeesList());

        addSection("الإحصائيات");
        TextView stats = new TextView(this);
        stats.setTextSize(16);
        stats.setPadding(0, 10, 0, 0);
        mainLayout.addView(stats);
        refreshStats(stats);
    }

    private void addSection(String text) {
        TextView tv = new TextView(this);
        tv.setText(text);
        tv.setTextSize(18);
        tv.setTypeface(null, Typeface.BOLD);
        tv.setPadding(0, 20, 0, 10);
        mainLayout.addView(tv);
    }

    private void addButton(String text, final View.OnClickListener listener) {
        Button btn = new Button(this);
        btn.setText(text);
        btn.setOnClickListener(listener);
        btn.setPadding(0, 10, 0, 10);
        mainLayout.addView(btn);
    }

    private void refreshStats(final TextView stats) {
        new Thread(() -> {
            Cursor c = db.rawQuery("SELECT SUM(CASE WHEN type='income' THEN amount ELSE 0 END) as inc, SUM(CASE WHEN type='expense' THEN amount ELSE 0 END) as exp FROM transactions", null);
            double inc = 0, exp = 0;
            if (c.moveToFirst()) {
                inc = c.getDouble(c.getColumnIndex("inc"));
                exp = c.getDouble(c.getColumnIndex("exp"));
            }
            c.close();

            Cursor c2 = db.rawQuery("SELECT SUM(base_salary + bonus - deduction) as sal FROM employees", null);
            double sal = 0;
            if (c2.moveToFirst()) {
                sal = c2.getDouble(c2.getColumnIndex("sal"));
            }
            c2.close();

            double profit = inc - exp - sal;
            final String result = String.format("الإيرادات: %.2f\nالمصروفات: %.2f\nالرواتب: %.2f\nصافي الربح: %.2f", inc, exp, sal, profit);

            runOnUiThread(() -> stats.setText(result));
        }).start();
    }

    private void showTransactionDialog(final String type) {
        AlertDialog.Builder builder = new AlertDialog.Builder(this);
        builder.setTitle(type.equals("income") ? "إضافة إيراد" : "إضافة مصروف");

        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        layout.setPadding(20, 20, 20, 20);

        final EditText desc = new EditText(this);
        desc.setHint("البيان");
        layout.addView(desc);

        final EditText cat = new EditText(this);
        cat.setHint("التصنيف");
        layout.addView(cat);

        final EditText amount = new EditText(this);
        amount.setHint("المبلغ");
        amount.setInputType(InputType.TYPE_CLASS_NUMBER | InputType.TYPE_NUMBER_FLAG_DECIMAL);
        layout.addView(amount);

        builder.setView(layout);
        builder.setPositiveButton("حفظ", (dialog, which) -> {
            String d = desc.getText().toString();
            String c = cat.getText().toString();
            double a = 0;
            try { a = Double.parseDouble(amount.getText().toString()); } catch (Exception e) {}
            db.execSQL("INSERT INTO transactions (type, category, description, amount, date) VALUES (?, ?, ?, ?, datetime('now'))", new Object[]{type, c, d, a});
            Toast.makeText(this, "تم الحفظ", Toast.LENGTH_SHORT).show();
        });
        builder.setNegativeButton("إلغاء", null);
        builder.show();
    }

    private void showEmployeeDialog() {
        AlertDialog.Builder builder = new AlertDialog.Builder(this);
        builder.setTitle("إضافة موظف");

        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        layout.setPadding(20, 20, 20, 20);

        final EditText name = new EditText(this);
        name.setHint("الاسم");
        layout.addView(name);

        final EditText role = new EditText(this);
        role.setHint("المسمى الوظيفي");
        layout.addView(role);

        final EditText base = new EditText(this);
        base.setHint("الراتب الأساسي");
        base.setInputType(InputType.TYPE_CLASS_NUMBER | InputType.TYPE_NUMBER_FLAG_DECIMAL);
        layout.addView(base);

        final EditText bonus = new EditText(this);
        bonus.setHint("المكافآت");
        bonus.setInputType(InputType.TYPE_CLASS_NUMBER | InputType.TYPE_NUMBER_FLAG_DECIMAL);
        layout.addView(bonus);

        final EditText deduction = new EditText(this);
        deduction.setHint("الخصومات");
        deduction.setInputType(InputType.TYPE_CLASS_NUMBER | InputType.TYPE_NUMBER_FLAG_DECIMAL);
        layout.addView(deduction);

        builder.setView(layout);
        builder.setPositiveButton("حفظ", (dialog, which) -> {
            String n = name.getText().toString();
            String r = role.getText().toString();
            double b = 0, bo = 0, d = 0;
            try { b = Double.parseDouble(base.getText().toString()); } catch (Exception e) {}
            try { bo = Double.parseDouble(bonus.getText().toString()); } catch (Exception e) {}
            try { d = Double.parseDouble(deduction.getText().toString()); } catch (Exception e) {}
            db.execSQL("INSERT INTO employees (name, role, base_salary, bonus, deduction, is_paid) VALUES (?, ?, ?, ?, ?, 0)", new Object[]{n, r, b, bo, d});
            Toast.makeText(this, "تم حفظ الموظف", Toast.LENGTH_SHORT).show();
        });
        builder.setNegativeButton("إلغاء", null);
        builder.show();
    }

    private void showEmployeesList() {
        AlertDialog.Builder builder = new AlertDialog.Builder(this);
        builder.setTitle("قائمة الموظفين");

        Cursor c = db.rawQuery("SELECT name, base_salary, bonus, deduction, is_paid FROM employees", null);
        StringBuilder sb = new StringBuilder();
        while (c.moveToNext()) {
            String name = c.getString(c.getColumnIndex("name"));
            double base = c.getDouble(c.getColumnIndex("base_salary"));
            double bo = c.getDouble(c.getColumnIndex("bonus"));
            double d = c.getDouble(c.getColumnIndex("deduction"));
            int paid = c.getInt(c.getColumnIndex("is_paid"));
            double net = base + bo - d;
            sb.append(name).append(": صافي ").append(String.format("%.2f", net)).append(" - ").append(paid == 1 ? "تم الصرف" : "بانتظار الصرف").append("\n");
        }
        c.close();

        TextView tv = new TextView(this);
        tv.setText(sb.length() > 0 ? sb.toString() : "لا يوجد موظفون");
        tv.setPadding(20, 20, 20, 20);
        builder.setView(tv);
        builder.setPositiveButton("إغلاق", null);
        builder.show();
    }
}