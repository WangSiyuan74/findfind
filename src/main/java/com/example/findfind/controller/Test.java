package com.example.findfind.controller;

import org.mindrot.jbcrypt.BCrypt;

public class Test {
    public static void main(String[] args) {
        String hash = BCrypt.hashpw("000000", BCrypt.gensalt());
        System.out.println(hash); // 将输出的字符串复制到上面的SQL中
    }
}
