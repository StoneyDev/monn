/// Items selectable before schema v6, by the asset name stored in `image_id`.
const legacyCounterStrikeItems = <String, ({String name, String imageId})>{
  'ak47Bloodsport': (
    name: 'AK-47 | Bloodsport',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGIGz3Uql'
        'XOLrxM-vMGmW8VNxu5Dx60noTyLwlcK3wiVI0POlPPNSIvycAWOD0eFkpN5lRi67gVN1'
        '5mmDw9egci_EPFAkDMQlTeZe4EXplNa0Yrvr5wbd345GyHioiC4b8G81tFuqg_k_',
  ),
  'ak47LegionOfAnubis': (
    name: 'AK-47 | Legion of Anubis',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGIGz3Uql'
        'XOLrxM-vMGmW8VNxu5Dx60noTyLwlcK3wiFO0POlPPNSIf6GDG6D_uJ_t-l9AX_nzBhw'
        '4TvWwo6udC2QbgZyWcN2RuMP4xHrlYDnYezm7geP3d5FyH3gznQeY_Oe4QY',
  ),
  'ak47LeetMuseo': (
    name: 'AK-47 | Leet Museo',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGIGz3Uql'
        'XOLrxM-vMGmW8VNxu5Dx60noTyLwlcK3wiVI0POlPPNSIfKAGnWRwvpJvOhuRz39xEly'
        '6jmHmdiqeS6UawMmCsBzFrRb4BLtx9DgPr635A3Xj45GySj5jzQJsHjwtGRbjQ',
  ),
  'm4a1SPrintstream': (
    name: 'M4A1-S | Printstream',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGIGz3Uql'
        'XOLrxM-vMGmW8VNxu5Dx60noTyL8ypexwjFS4_ega6F_H_OGMWrEwL9lj_F7Rienhgk1'
        'tjyIpYPwJiPTcAAoCpsiEO5ZsUbpm9C2Zuni4VHW3o5EzSX62HxP7Sg96-hWVqYi_6TJ'
        'z1aW0nxrkGs',
  ),
  'uspSPrintstream': (
    name: 'USP-S | Printstream',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGIGz3Uql'
        'XOLrxM-vMGmW8VNxu5Dx60noTyLkjYbf7itX6vytbbZSI-WsG3SA_v5kue99XD2hkBwq'
        'jDGMnYftb3yUPFR0XsNyRrNc5kO5ltziMenr5lONj4kXyi2riywc7y9o5LtQAqQ7uvqA'
        'kScWnv4',
  ),
  'glock18RameseSReach': (
    name: "Glock-18 | Ramese's Reach",
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGIGz3Uql'
        'XOLrxM-vMGmW8VNxu5Dx60noTyL2kpnj9h1Y-s2pZKtuK8-BD2qKxP1JvOhuRz39kUkk'
        '42TcztmuIHOVb1cpCcZ1EeBY5BLtkIDgNOqwtALXjI0Un3r4jDQJsHidobtL7w',
  ),
  'stilettoSlaughter': (
    name: '★ Stiletto Knife | Slaughter',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGIGz3Uql'
        'XOLrxM-vMGmW8VNxu5Dx60noTyL6kJ_m-B1I-_uibbB5L8-SA1iKxOxksd5lRi67gVNy'
        '4GjTydv9JHvEZgJzC5NxTecD4xe9ltGxP7_r7gaK34hMzyr_jiob8G81tBYNQxXS',
  ),
  'bayonetTigerTooth': (
    name: '★ Bayonet | Tiger Tooth',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGIGz3Uql'
        'XOLrxM-vMGmW8VNxu5Dx60noTyLzn4_v8ydP0POgV7BkJ_WBMWiCwOBxtd5lRi67gVMh'
        'sGrTntn4ci-ROAYlXMBwE7YL5BaxxIHjY-vq7w3X398RxS78iylK8G81tBow9RWL',
  ),
  'ursusFade': (
    name: '★ Ursus Knife | Fade',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGIGz3Uql'
        'XOLrxM-vMGmW8VNxu5Dx60noTyL6kJ_m-B1O_eG7e5tsIc-VD2OV_uJ_t-l9AXzml00i'
        '527XzouseH7GblAjX5N3R-NbuhLswYfjY-zj7laKjdkRyX_gznQeK-1-7hY',
  ),
  'prismaCase': (
    name: 'Prisma Case',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGJKz2lu_'
        'XsnXwtmkJjSU91dh8bj35VTqVBP4io_fr3AV6aD8O6BpdKKQVmPEwr1zs-c8Tnngl09w'
        '52zTmY2sc3jBag8jXpohE_lK7Ede7E2Kfw',
  ),
  'prisma2Case': (
    name: 'Prisma 2 Case',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGJKz2lu_'
        'XsnXwtmkJjSU91dh8bj35VTqVBP4io_fr3cV6vT9avBvefWWDDGTxbZ14rhsTX7qkE90'
        'sDiHwt2pdC-TblJ2DsB1QPlK7Ee9riHKAA',
  ),
  'gammaCase': (
    name: 'Gamma Case',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGJKz2lu_'
        'XsnXwtmkJjSU91dh8bj35VTqVBP4io_frHEVtvP5bPZrd6XECmOSxe0v4bRoTnnjwBki'
        'tWrRm4yoeX3GagMnCZZ2FPlK7EcEv22BnQ',
  ),
  'revolutionCase': (
    name: 'Revolution Case',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGJKz2lu_'
        'XsnXwtmkJjSU91dh8bj35VTqVBP4io_frnAVvfb6aqduc_TFVjTCxbx05OU4S3jilE9w'
        '4DzRnImtIy2Sa1JzDJEhRPlK7EcO4U8gfA',
  ),
  'shadowCase': (
    name: 'Shadow Case',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGJKz2lu_'
        'XsnXwtmkJjSU91dh8bj35VTqVBP4io_fpGxet6H-O_Q6dfXCDzfJl7ci6bZoG3zjx0xz'
        '4ziEztj8IiiRa1QkWZdwW6dU5RegDbP-',
  ),
  'spectrumCase': (
    name: 'Spectrum Case',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGJKz2lu_'
        'XsnXwtmkJjSU91dh8bj35VTqVBP4io_frHQV7qCra_JscqPGCzLCl78ktuAxHSzmzUh_'
        'sjvWzdqoI33CaQF2DscjR_lK7EeF3oM7TA',
  ),
  'falchionCase': (
    name: 'Falchion Case',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGJKz2lu_'
        'XsnXwtmkJjSU91dh8bj35VTqVBP4io_fpWwI7Pb-P6Y5dvPEDGSSlrsh57U8HHHiwx5y'
        't2-Dwo7_JSnCOw8oCJF0W6dU5dgrLNA1',
  ),
  'horizonCase': (
    name: 'Horizon Case',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGJKz2lu_'
        'XsnXwtmkJjSU91dh8bj35VTqVBP4io_fr3IV6vSrbfw8eaiWCjWVkewgseM9TXyxl0wi'
        '6mSHn9-tIHqUbg5yDpEmEPlK7EcXFmSLsw',
  ),
  'recoilCase': (
    name: 'Recoil Case',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGJKz2lu_'
        'XsnXwtmkJjSU91dh8bj35VTqVBP4io_frnMVu6b-avA-JqSSCjSWwuhz47U9TCzlxh9y'
        't2WGnNqgIi-fbgUkWMNxFPlK7EdIJF6a2Q',
  ),
  'skeletonFade': (
    name: '★ Skeleton Knife | Fade',
    imageId:
        'i0CoZ81Ui0m-9KwlBY1L_18myuGuq1wfhWSaZgMttyVfPaERSR0Wqmu7LAocGIGz3Uql'
        'XOLrxM-vMGmW8VNxu5Dx60noTyL6kJ_m-B1I5PeibbBiLs-SD1iWwOpzj-1gSCGn20kj'
        't2-En9mpcCmQag8hXsciQeJYthW9kILkMLji4g3Ygo8Uznj6jX9XrnE8raC5r1M',
  ),
};
