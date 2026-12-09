#!/usr/bin/env python3
"""
gen-view.py — vygeneruje view_introspect.rs pro rust-view.

Rustový backend skládá všechny struktury do jednoho záznamu (CmmBasic),
takže záznam nemá metody type_name ()/subitems ()/properties (), které má
Vala (cparser.py --vala, old_aux). Tenhle skript čte gramatiku a vygeneruje
pro view stejnou introspekci:

  type_name (tag)          jméno typu podle type_tag (cparser.py --rust)
  subitems (node)          poduzly: pole-ukazatele a prvky seznamů
  properties (node)        tabulka polí (bool/int/str/enum/pointer/seznam)

Navíc pár helperů pro strom tříd (CmmClassDecl, deklarátory), které jsou
specifické pro cmm.g; když pole v gramatice není, helper vrátí None.

Použití: python3 gen-view.py -o view_introspect.rs
"""

from __future__ import print_function

import os, sys, argparse

HERE = os.path.dirname (os.path.abspath (__file__))
ROOT = os.path.abspath (os.path.join (HERE, "..", "..", ".."))
for sub in ["grm", "code"] :
    path = os.path.join (ROOT, sub)
    if path not in sys.path :
        sys.path.insert (0, path)

from grammar import Grammar
from cparser import CParser

GRAMMAR = os.path.join (ROOT, "cmm-example", "cmm.g")


def q (text) :
    return '"' + text.replace ("\\", "\\\\").replace ('"', '\\"') + '"'


def compose (grammar) :
    """stejná kompozice jako generátor (composed_name polí)"""
    parser = CParser ()
    parser.rust = True
    for type in grammar.struct_list :
        parser.add_conv (grammar, type)
    parser.composeStructures (grammar)
    return parser


def chain_fields (type, own_fields) :
    """pole typu včetně předků (základ první), bez duplicitního přístupu

    own_fields je kopie field_list před kompozicí: composeStructures
    doplňuje složená pole do kořene, takže kořenový field_list už by
    obsahoval pole všech typů."""
    chain = [ ]
    t = type
    while t != None :
        chain.append (t)
        t = t.super_type
    chain.reverse ()

    result = [ ]
    seen = set ()
    for t in chain :
        for field in own_fields [t.type_name] :
            if field.field_name == "type_tag" :
                continue
            access = field.composed_name or field.field_name
            if access in seen :
                continue
            seen.add (access)
            result.append (field)
    return result


def composed (type, field_name) :
    """composed_name pole deklarovaného v typu nebo jeho předcích"""
    t = type
    while t != None :
        if field_name in t.fields :
            field = t.fields [field_name]
            return field.composed_name or field.field_name
        t = t.super_type
    return field_name


def field_kind (grammar, field) :
    if field.is_bool :
        return "bool"
    if field.is_enum :
        return "enum"
    if field.is_str :
        return "str"
    if field.is_list :
        return "list"
    if field.is_int or field.is_utiny or field.is_tiny or field.is_ushort \
       or field.is_short or field.is_uint or field.is_ulong or field.is_long :
        return "int"
    if field.is_ptr or field.field_type in grammar.struct_dict :
        return "ptr"
    return "unknown"


def gen_subitems (grammar, parser, own_fields, lines) :
    lines.append ("pub fn subitems<'a> (node : &'a CmmBasic) -> Vec<(&'static str, &'a CmmBasic)>")
    lines.append ("{")
    lines.append ("   let mut v : Vec<(&'static str, &'a CmmBasic)> = Vec::new ();")
    lines.append ("   match node.type_tag")
    lines.append ("   {")
    for type in grammar.struct_list :
        fields = chain_fields (type, own_fields)
        ptrs = [ ]
        lists = [ ]
        for field in fields :
            if field.hidden :
                continue
            if field.is_list :
                lists.append (field)
            elif field.field_type in grammar.struct_dict or field.is_ptr :
                if getattr (field, "enum_type", None) == None :
                    ptrs.append (field)
        if not ptrs and not lists :
            continue
        lines.append ("      " + str (parser.rust_type_ids [type.type_name]) + " =>")
        lines.append ("      {")
        for field in ptrs :
            access = parser.identifier (field.composed_name or field.field_name)
            lines.append ("         if let Some (x) = node." + access + ".as_ref ()")
            lines.append ("         { v.push ((" + q (field.field_name) + ", & **x)); }")
        for field in lists :
            access = parser.identifier (field.composed_name or field.field_name)
            label = "item" if field.field_name == "items" else field.field_name
            lines.append ("         for x in node." + access + ".iter ()")
            lines.append ("         { v.push ((" + q (label) + ", & **x)); }")
        lines.append ("      }")
    lines.append ("      _ => { }")
    lines.append ("   }")
    lines.append ("   v")
    lines.append ("}")
    lines.append ("")


def gen_properties (grammar, parser, own_fields, lines) :
    lines.append ("pub fn properties (node : &CmmBasic) -> Vec<(String, String)>")
    lines.append ("{")
    lines.append ("   let mut v : Vec<(String, String)> = Vec::new ();")
    lines.append ("   match node.type_tag")
    lines.append ("   {")
    for type in grammar.struct_list :
        fields = chain_fields (type, own_fields)
        if not fields :
            continue
        lines.append ("      " + str (parser.rust_type_ids [type.type_name]) + " =>")
        lines.append ("      {")
        for field in fields :
            access = parser.identifier (field.composed_name or field.field_name)
            kind = field_kind (grammar, field)
            name = q (field.field_name)
            if kind == "bool" or kind == "int" :
                value = 'format! ("{}", node.' + access + ")"
            elif kind == "enum" :
                value = 'format! ("{:?}", node.' + access + ")"
            elif kind == "str" :
                value = "node." + access + ".clone ()"
            elif kind == "list" :
                value = 'format! ("{} item(s)", node.' + access + ".len ())"
            elif kind == "ptr" :
                value = ('match node.' + access + '.as_ref () { Some (x) => ' +
                         'type_name (x.type_tag).to_string (), None => ' +
                         '"null".to_string () }')
            else :
                value = '"?".to_string ()'
            lines.append ("         v.push ((" + name + ".to_string (), " + value + "));")
        lines.append ("      }")
    lines.append ("      _ => { }")
    lines.append ("   }")
    lines.append ("   v")
    lines.append ("}")
    lines.append ("")


def gen_helpers (grammar, parser, lines) :
    root = grammar.struct_dict ["CmmBasic"]
    present = set ()
    for field in root.field_list :
        present.add (field.field_name)
        if field.composed_name :
            present.add (field.composed_name)

    # field (logické jméno) -> přístup ke složenému poli
    wanted = ["simp_name", "members", "declarator", "qual_name",
              "inner_declarator", "body", "id"]
    access = { }
    for name in wanted :
        for field in root.field_list :
            if field.field_name == name and \
               (field.composed_name == "" or field.composed_name == name) :
                access [name] = field.composed_name or field.field_name
                break
        if name not in access :
            for field in root.field_list :
                if field.field_name == name :
                    access [name] = field.composed_name or field.field_name
                    break

    lines.append ("pub fn type_has (node : &CmmBasic, name : &str) -> bool")
    lines.append ("{ type_name (node.type_tag) == name }")
    lines.append ("")

    lines.append ("pub fn field<'a> (node : &'a CmmBasic, name : &str) -> Option<&'a CmmBasic>")
    lines.append ("{")
    lines.append ("   match name")
    lines.append ("   {")
    for name in wanted :
        if name == "id" :
            continue   # String, not a pointer field (see id_string)
        if name in access :
            lines.append ("      " + q (name) + " => node." +
                          parser.identifier (access [name]) + ".as_deref (),")
    lines.append ("      _ => None")
    lines.append ("   }")
    lines.append ("}")
    lines.append ("")

    if "id" in access :
        lines.append ("pub fn id_string (node : &CmmBasic) -> Option<String>")
        lines.append ("{")
        lines.append ("   if node." + parser.identifier (access ["id"]) +
                      ".is_empty () { None } else { Some (node." +
                      parser.identifier (access ["id"]) + ".clone ()) }")
        lines.append ("}")
        lines.append ("")

    if "body" in access :
        lines.append ("pub fn has_body (node : &CmmBasic) -> bool")
        lines.append ("{ node." + parser.identifier (access ["body"]) + ".is_some () }")
        lines.append ("")

    # seznam členů třídy: members (CmmStatSect) -> items (složené jméno!)
    if "members" in access and "CmmStatSect" in grammar.struct_dict :
        t = grammar.struct_dict ["CmmStatSect"]
        items = composed (t, "items")
        lines.append ("pub fn class_member_nodes<'a> (node : &'a CmmBasic) -> Vec<&'a CmmBasic>")
        lines.append ("{")
        lines.append ("   let mut v = Vec::new ();")
        lines.append ("   if let Some (m) = node." + parser.identifier (access ["members"]) +
                      ".as_ref ()")
        lines.append ("   { for x in m." + parser.identifier (items) +
                      ".iter () { v.push (& **x); } }")
        lines.append ("   v")
        lines.append ("}")
        lines.append ("")

    # položky deklarace: CmmSimpleDecl -> items (složené jméno!)
    if "CmmSimpleDecl" in grammar.struct_dict :
        t = grammar.struct_dict ["CmmSimpleDecl"]
        items = composed (t, "items")
        lines.append ("pub fn decl_item_nodes<'a> (node : &'a CmmBasic) -> Vec<&'a CmmBasic>")
        lines.append ("{")
        lines.append ("   node." + parser.identifier (items) + ".iter ().map (|x| & **x).collect ()")
        lines.append ("}")
        lines.append ("")

    lines.append ("pub fn declarator_name (node : &CmmBasic) -> Option<String>")
    lines.append ("{")
    lines.append ("   if type_has (node, \"CmmBasicDeclarator\")")
    lines.append ("   {")
    lines.append ("      if let Some (q) = field (node, \"qual_name\")")
    lines.append ("      {")
    lines.append ("         if let Some (id) = id_string (q) { return Some (id); }")
    lines.append ("         return Some (type_name (q.type_tag).to_string ());")
    lines.append ("      }")
    lines.append ("   }")
    lines.append ("   if let Some (inner) = field (node, \"inner_declarator\")")
    lines.append ("   { return declarator_name (inner); }")
    lines.append ("   None")
    lines.append ("}")
    lines.append ("")


def main (argv = None) :
    if argv == None :
        argv = sys.argv [1 :]
    ap = argparse.ArgumentParser (description = __doc__)
    ap.add_argument ("-o", "--code", default = "", help = "output file")
    args = ap.parse_args (argv)

    grammar = Grammar ()
    grammar.openFile (GRAMMAR)
    grammar.parseRules ()
    grammar.close ()

    own_fields = { t.type_name : list (t.field_list) for t in grammar.struct_list }
    parser = compose (grammar)

    lines = [ ]
    lines.append ("// view_introspect.rs — generated by gen-view.py; do not edit")
    lines.append ("")
    lines.append ("use crate::cmm_parser::CmmBasic;")
    lines.append ("")
    lines.append ("pub fn type_name (tag : i32) -> &'static str")
    lines.append ("{")
    lines.append ("   match tag")
    lines.append ("   {")
    for type in grammar.struct_list :
        lines.append ("      " + str (parser.rust_type_ids [type.type_name]) +
                      " => " + q (type.type_name) + ",")
    lines.append ("      _ => \"?\"")
    lines.append ("   }")
    lines.append ("}")
    lines.append ("")

    gen_helpers (grammar, parser, lines)
    gen_subitems (grammar, parser, own_fields, lines)
    gen_properties (grammar, parser, own_fields, lines)

    text = "\n".join (lines) + "\n"
    if args.code != "" :
        with open (args.code, "w") as f :
            f.write (text)
    else :
        sys.stdout.write (text)
    return 0


if __name__ == "__main__" :
    sys.exit (main ())
