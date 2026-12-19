;;; build.el --- Publish Amir Mohammad's blog -*- lexical-binding: t; -*-
;; Usage: emacs --batch -l build.el

(require 'ox-publish)
(setq org-html-htmlize-output-type nil)

(defconst my/site-title "Amir Mohammad")

(defun my/post-date (info)
  "Return the formatted #+DATE of the current file as a string, or nil."
  (ignore-errors
    (let ((raw (plist-get info :date)))
      (when raw
        (let* ((text (if (stringp raw) raw (org-element-interpret-data raw)))
               (ts (org-timestamp-from-string text)))
          (when ts
            (format-time-string "%B %-e, %Y" (org-timestamp-to-time ts))))))))

(defun my/html-preamble (info)
  "Site-wide header: brand + nav, plus a date kicker for dated posts."
  (let ((date (my/post-date info)))
    (concat
     "<nav>\n"
     (format "<a href=\"/index.html\">%s</a>\n" my/site-title)
     "<a href=\"/posts/sitemap.html\">Posts</a>\n"
     "<a href=\"/about.html\">About</a>\n"
     "<a href=\"/reading.html\">Reading</a>\n"
     "<a href=\"/contact.html\">Contact</a>\n"
     "</nav>\n"
     (when date (format "<p class=\"kicker\">%s</p>\n" date)))))

(defun my/html-postamble (info)
  "Site-wide footer; dated pages get a gentle way back."
  (let ((date (my/post-date info)))
    (concat
     "<footer class=\"site-footer\">\n"
     (when date "<p class=\"backlink\"><a href=\"/posts/sitemap.html\">← All posts</a></p>\n")
     (format "<p class=\"fineprint\">© %s %s · Grown slowly with Emacs &amp; Org-mode</p>\n"
             (format-time-string "%Y") my/site-title)
     "</footer>")))

(defun my/sitemap-entry (entry style project)
  "Format a posts-project sitemap entry as: Title <date chip>."
  (let* ((date (org-publish-find-date entry project))
         (title (org-publish-find-title entry project)))
    (format "- [[file:%s][%s]] (%s)"
            entry title
            (format-time-string "%b %-e, %Y" date))))

;;; ---------------------------------------------------------------------
;;; Publishing projects
;;; ---------------------------------------------------------------------
(defconst my/html-properties
  (list
   :publishing-function 'org-html-publish-to-html
   :headline-levels 4
   :auto-preamble t
   :with-author nil
   :with-creator nil
   :section-numbers nil
   :time-stamp-file nil
   :with-toc nil
   :html-doctype "html5"
   :html-html5-fancy t
   :html-head-include-default-style nil
   :html-head-include-scripts nil
   :html-preamble 'my/html-preamble
   :html-postamble 'my/html-postamble))

(setq org-publish-project-alist
      (list
       ;; Top-level pages (index, about, reading, contact)
       (append
        (list "website-pages"
              :base-directory "./contents/"
              :base-extension "org"
              :exclude "posts/"
              :recursive nil
              :publishing-directory "./docs/")
        my/html-properties)
       ;; Posts, with an auto-generated archive page (All Posts)
       (append
        (list "website-posts"
              :base-directory "./contents/posts/"
              :base-extension "org"
              :recursive t
              :publishing-directory "./docs/posts/"
              :auto-sitemap t
              :sitemap-filename "sitemap.org"
              :sitemap-title "All Posts"
              :sitemap-sort-files 'anti-chronologically
              :sitemap-format-entry 'my/sitemap-entry)
        my/html-properties)
       ;; Images
       (list "website-static"
             :base-directory "./public/"
             :base-extension "jpg\\|png\\|gif\\|svg\\|ico"
             :publishing-directory "./docs/public/"
             :recursive t
             :publishing-function 'org-publish-attachment)
       (list "website" :components
             '("website-posts" "website-pages" "website-static"))))

;;; Publish everything
(org-publish "website" t)
