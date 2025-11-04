#!.venv/bin/python
# from selenium.webdriver import Firefox
# from selenium.webdriver.firefox.options import Options
# from selenium.webdriver.firefox.firefox_profile import FirefoxProfile
# import time
#
# options = Options()
# firefox_profile = FirefoxProfile()
# options.profile = firefox_profile
#
# driver = Firefox(options=options)
# driver.get("https://www.apkmirror.com/instagram/instagram-instagram")
#
# time.sleep(1000000)
# driver.quit()
#

# pip3 install undetected-chromedriver
import undetected_chromedriver as uc
import requests

from selenium.webdriver.common.by import By
from selenium.common.exceptions import NoSuchElementException
from time import sleep
from sys import stderr, argv
from json import load
from os import path

def eprint(*args, **kwargs):
    kwargs["file"] = stderr
    print(*args, **kwargs)

def browse_apkmirror(driver, link):
    # visit the target page
    driver.get(link)

    # wait for the interstitial page to load
    link = "gt9378gbgufqoni"
    while True:
        try:
            button = driver.find_element(by=By.CLASS_NAME, value="downloadButton")
            olink = link
            link = button.get_attribute("href")
            if olink != link:
                eprint(link)
                while True:
                    try:
                        driver.find_element(By.ID, value="qc-cmp2-ui")
                        eprint("ad prompt is open, wait")
                        more = driver.find_element(By.ID, value="more-options-btn")
                        more.click()
                        sleep(.5)
                        rej = driver.find_element(By.ID, value="reject-all-btn")
                        rej.click()
                        sleep(1)
                    except NoSuchElementException:
                        break

                if any((j in link for j in ("#all_versions", "#downloads"))):
                    eprint("clicking buttonnn")
                    button.click()
                    sleep(1)

                if "download/?key=" in link:
                    button.click()
                    break
            # if link is not None:
            #     break
            # eprint(link)
        except NoSuchElementException:
            pass
        sleep(1)

    eprint("searching for element \"here\"")
    while True:
        try:
            here = driver.find_element(By.ID, "download-link")
            link = here.get_attribute("href")
            break
        except NoSuchElementException:
            pass
        sleep(1)

    user_agent = driver.execute_script("return navigator.userAgent;")

    return link, user_agent

def usage():
    eprint("Usage: get_apk.py <download-folder>")
    exit(1)

if __name__ == "__main__":
    try:
        output = argv[1]
    except IndexError:
        usage()

    if not path.exists(output) or not path.isdir(output):
        eprint(f"error: {output} doesn't exists or isn't a folder")
        exit(2)

    # instantiate a Chrome browser
    options = uc.ChromeOptions()
    prefs = {
        "download.prompt_for_download": True,
    }
    options.add_experimental_option("prefs", prefs)

    driver = uc.Chrome(
        use_subprocess=False,
        # headless=True,
        options=options
    )

    with open("packages.json") as f:
        input = load(f)

    for p, data in input.items():
        v = data['version']
        fout = f"{output}/{p}-{v}.apkm"
        if path.exists(fout):
            eprint(f"apk already exists for package {p} version {v}")
            continue

        eprint(f"getting apk for {p}")
        link, user_agent = browse_apkmirror(driver, data["apkmirror"])

        with requests.get(link, headers={"user-agent": user_agent}, stream=True) as r:
            r.raise_for_status()
            with open(fout, 'wb') as f:
                for chunk in r.iter_content(chunk_size=8192):
                    # If you have chunk encoded response uncomment if
                    # and set chunk_size parameter to None.
                    #if chunk:
                    f.write(chunk)

    # quit webdriver
    driver.quit()

    # download using requests



